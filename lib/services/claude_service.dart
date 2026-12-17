import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../i18n/app_strings.dart';
import '../i18n/script_controller.dart';
import '../models/models.dart';
import 'onboarding_service.dart';

class ClaudeService {
  /// Nombre maximal de messages d'historique envoyés au serveur.
  /// Sans fenêtre, tout l'historique chargé (jusqu'à 100 messages) partait
  /// à chaque requête : coût et latence croissaient à chaque tour de chat.
  /// 16 messages = 8 échanges, largement assez de contexte pédagogique.
  static const _historyWindow = 16;

  /// Corps de la requête envoyée à l'Edge Function `chat`.
  ///
  /// Le client ne choisit NI le modèle, NI les instructions de Naxçi, NI la
  /// longueur de la réponse : tout cela est fixé côté serveur (dépôt privé
  /// `linguace-core`). Il n'envoie que la conversation, la langue de réponse
  /// (FR, EN, RU, CE), le niveau de l'apprenant et, si connue, l'écriture
  /// du tchétchène choisie (`latin` ou `cyrillic`) : le serveur convertit
  /// alors lui-même le tchétchène des réponses dans cette écriture. Sans
  /// [script], le serveur garde son ancien comportement.
  static Map<String, dynamic> buildRequestBody({
    required List<ChatMessage> messages,
    required String language,
    LearnerLevel level = LearnerLevel.beginner,
    ChechenScript? script,
  }) {
    // Fenêtre glissante : seuls les derniers messages partent.
    final list = messages.length > _historyWindow
        ? messages.sublist(messages.length - _historyWindow)
        : messages.toList();

    // L'API Claude exige que le premier message soit de l'utilisateur.
    // On ignore les messages d'accueil (ou d'assistant en tête de fenêtre).
    int start = 0;
    while (start < list.length && !list[start].isUser) {
      start++;
    }

    final apiMessages = list.sublist(start).map((m) => {
          'role': m.isUser ? 'user' : 'assistant',
          'content': m.text,
        }).toList();

    if (apiMessages.isEmpty) {
      throw Exception('Aucun message utilisateur à envoyer.');
    }

    return {
      'language': language,
      'level': level.key,
      if (script != null) 'script': script.key,
      'messages': apiMessages,
    };
  }

  /// Envoie la conversation à Naxçi et renvoie sa réponse complète.
  ///
  /// Si [onDelta] est fourni, la réponse arrive en **streaming** : le
  /// callback reçoit le texte accumulé à chaque fragment. Si l'Edge
  /// Function déployée ne streame pas encore, repli transparent sur la
  /// réponse JSON classique.
  static Future<String> send({
    required List<ChatMessage> messages,
    required String language,
    LearnerLevel level = LearnerLevel.beginner,
    ChechenScript? script,
    void Function(String accumulated)? onDelta,
  }) async {
    final body = buildRequestBody(
      messages: messages,
      language: language,
      level: level,
      script: script,
    );

    if (onDelta != null) {
      return _sendStreaming(body, onDelta);
    }

    try {
      // Appel via l'Edge Function `chat` : la clé Anthropic, le modèle et
      // les instructions restent côté serveur.
      final res = await Supabase.instance.client.functions
          .invoke('chat', body: body)
          .timeout(const Duration(seconds: 60));

      return _parseJsonReply(res.data);
    } on FunctionException catch (e) {
      // Erreurs durcies côté serveur (tâche #7).
      if (e.status == 401) throw Exception(tr('err.session_expired'));
      if (e.status == 429) throw Exception(tr('err.quota_reached'));
      final details = e.details;
      if (details is Map && details['error'] is Map) {
        throw Exception(details['error']['message'] ?? tr('err.generic'));
      }
      throw Exception(
        'La fonction « chat » est-elle déployée ? '
        '(supabase functions deploy chat)',
      );
    }
  }

  /// Extrait le texte d'une réponse JSON Anthropic (ou lève son erreur).
  static String _parseJsonReply(dynamic data) {
    if (data is Map) {
      final content = data['content'];
      if (content is List && content.isNotEmpty) {
        final first = content.first;
        if (first is Map && first['text'] is String) {
          return first['text'] as String;
        }
      }
      final error = data['error'];
      if (error != null) {
        final msg = error is Map ? error['message'] : error.toString();
        throw Exception(msg ?? 'Erreur inconnue.');
      }
    }
    throw Exception('Réponse inattendue du serveur de chat.');
  }

  /// Chemin streaming : POST direct sur l'Edge Function avec
  /// `stream: true`, lecture du flux SSE Anthropic ligne par ligne.
  /// Si la fonction renvoie du JSON (pas encore redéployée, ou erreur
  /// amont), on parse le corps complet comme avant — déploiement sûr.
  static Future<String> _sendStreaming(
    Map<String, dynamic> body,
    void Function(String accumulated) onDelta,
  ) async {
    final session = Supabase.instance.client.auth.currentSession;
    final req = http.Request(
      'POST',
      Uri.parse('${AppConfig.supabaseUrl}/functions/v1/chat'),
    )
      ..headers.addAll({
        'Content-Type': 'application/json',
        'apikey': AppConfig.supabaseAnonKey,
        'Authorization':
            'Bearer ${session?.accessToken ?? AppConfig.supabaseAnonKey}',
      })
      ..body = jsonEncode({...body, 'stream': true});

    final client = http.Client();
    try {
      final res =
          await client.send(req).timeout(const Duration(seconds: 30));
      // Erreurs durcies côté serveur (tâche #7) : statut HTTP explicite.
      if (res.statusCode == 401) throw Exception(tr('err.session_expired'));
      if (res.statusCode == 429) throw Exception(tr('err.quota_reached'));
      final contentType = res.headers['content-type'] ?? '';

      if (!contentType.contains('text/event-stream')) {
        // Réponse JSON : fonction non redéployée ou erreur amont.
        final text = await res.stream
            .bytesToString()
            .timeout(const Duration(seconds: 60));
        return _parseJsonReply(jsonDecode(text));
      }

      final buffer = StringBuffer();
      // Timeout INTER-fragments (se réarme à chaque ligne reçue) : un flux
      // sain ne reste jamais 45 s sans rien émettre.
      final lines = res.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .timeout(const Duration(seconds: 45),
              onTimeout: (sink) => sink.close());

      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty) continue;
        final event = jsonDecode(payload);
        if (event is! Map) continue;
        switch (event['type']) {
          case 'content_block_delta':
            final delta = event['delta'];
            if (delta is Map && delta['type'] == 'text_delta') {
              buffer.write(delta['text'] as String? ?? '');
              onDelta(buffer.toString());
            }
          case 'error':
            final err = event['error'];
            throw Exception(err is Map
                ? (err['message'] ?? 'Erreur de flux.')
                : 'Erreur de flux.');
        }
      }

      if (buffer.isEmpty) {
        throw Exception('Réponse vide du serveur de chat.');
      }
      return buffer.toString();
    } finally {
      client.close();
    }
  }
}
