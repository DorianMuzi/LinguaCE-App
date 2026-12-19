import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class ChatService {
  static final _client = Supabase.instance.client;
  static const _limit = 100;

  /// Date du plus ancien message chargé quand la fenêtre est pleine : des
  /// messages plus anciens peuvent exister en base, et [replaceHistory] ne
  /// doit pas les effacer.
  static DateTime? _windowStart;

  /// Charge les [_limit] derniers messages de l'utilisateur connecté, du plus
  /// ancien au plus récent.
  static Future<List<ChatMessage>> loadMessages() async {
    _windowStart = null;
    final user = _client.auth.currentUser;
    if (user == null) return [];

    try {
      // Tri décroissant pour que la limite garde les messages récents.
      final rows = await _client
          .from('chat_messages')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(_limit);

      final messages = messagesFromNewestRows(rows);
      if (messages.length == _limit) _windowStart = messages.first.timestamp;
      return messages;
    } catch (_) {
      return []; // Table absente ou erreur réseau → historique vide
    }
  }

  /// Convertit des lignes reçues de la plus récente à la plus ancienne en
  /// messages dans l'ordre chronologique.
  @visibleForTesting
  static List<ChatMessage> messagesFromNewestRows(
          List<Map<String, dynamic>> rows) =>
      rows.reversed
          .map((r) => ChatMessage(
                text: r['content'] as String,
                isUser: r['role'] == 'user',
                timestamp: DateTime.parse(r['created_at'] as String),
              ))
          .toList();

  /// Persiste un message (fire-and-forget — les erreurs réseau sont ignorées).
  static Future<void> saveMessage(ChatMessage message) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      await _client.from('chat_messages').insert({
        'user_id': user.id,
        'role': message.isUser ? 'user' : 'assistant',
        'content': message.text,
      });
    } catch (_) {
      // Silencieux : ne pas bloquer l'UI si le réseau est absent
    }
  }

  /// Efface tout l'historique de l'utilisateur connecté.
  static Future<void> clearHistory() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('chat_messages').delete().eq('user_id', user.id);
    _windowStart = null;
  }

  /// Remplace l'historique chargé par [messages] (après édition /
  /// régénération). Les messages antérieurs à la fenêtre chargée sont gardés.
  static Future<void> replaceHistory(List<ChatMessage> messages) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    try {
      var deletion =
          _client.from('chat_messages').delete().eq('user_id', user.id);
      final start = _windowStart;
      if (start != null) {
        deletion = deletion.gte('created_at', start.toUtc().toIso8601String());
      }
      await deletion;
      if (messages.isEmpty) return;
      await _client.from('chat_messages').insert(
            messages
                .map((m) => {
                      'user_id': user.id,
                      'role': m.isUser ? 'user' : 'assistant',
                      'content': m.text,
                      // En UTC : une heure locale sans fuseau serait lue
                      // comme UTC et fausserait l'ordre des messages.
                      'created_at': m.timestamp.toUtc().toIso8601String(),
                    })
                .toList(),
          );
    } catch (_) {
      // Silencieux : ne pas bloquer l'UI
    }
  }
}
