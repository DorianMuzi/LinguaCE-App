import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class ChatService {
  static const _limit = 100;

  /// Remplacent le client et le compte connecté dans les tests.
  @visibleForTesting
  static SupabaseClient? debugClient;
  @visibleForTesting
  static String? debugUserId;

  static SupabaseClient get _client => debugClient ?? Supabase.instance.client;
  static String? get _userId => debugUserId ?? _client.auth.currentUser?.id;

  /// `created_at` donné par la base à chaque message qui y est enregistré, tel
  /// quel. Un message absent d'ici (accueil, erreur, envoi raté) n'est pas en
  /// base.
  static final _savedAt = Expando<String>();

  /// Les écritures partent une par une : une suppression ne doit pas doubler
  /// l'enregistrement d'un message encore en route.
  static Future<void> _queue = Future.value();

  static Future<void> _inOrder(Future<void> Function() write) {
    final result = _queue.then((_) => write());
    _queue = result.catchError((Object _) {});
    return result;
  }

  /// Charge les [_limit] derniers messages de l'utilisateur connecté, du plus
  /// ancien au plus récent.
  static Future<List<ChatMessage>> loadMessages() async {
    final userId = _userId;
    if (userId == null) return [];

    try {
      // Tri décroissant pour que la limite garde les messages récents.
      final rows = await _client
          .from('chat_messages')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(_limit);

      return messagesFromNewestRows(rows);
    } catch (_) {
      return []; // Table absente ou erreur réseau → historique vide
    }
  }

  /// Convertit des lignes reçues de la plus récente à la plus ancienne en
  /// messages dans l'ordre chronologique.
  @visibleForTesting
  static List<ChatMessage> messagesFromNewestRows(
          List<Map<String, dynamic>> rows) =>
      rows.reversed.map((r) {
        final createdAt = r['created_at'] as String;
        final message = ChatMessage(
          text: r['content'] as String,
          isUser: r['role'] == 'user',
          timestamp: DateTime.parse(createdAt),
        );
        _savedAt[message] = createdAt;
        return message;
      }).toList();

  /// Persiste un message (fire-and-forget — les erreurs réseau sont ignorées).
  static Future<void> saveMessage(ChatMessage message) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      await _inOrder(() async {
        final row = await _client
            .from('chat_messages')
            .insert({
              'user_id': userId,
              'role': message.isUser ? 'user' : 'assistant',
              'content': message.text,
            })
            .select('created_at')
            .single();
        _savedAt[message] = row['created_at'] as String;
      });
    } catch (_) {
      // Silencieux : ne pas bloquer l'UI si le réseau est absent
    }
  }

  /// Efface tout l'historique de l'utilisateur connecté.
  static Future<void> clearHistory() async {
    final userId = _userId;
    if (userId == null) return;
    await _inOrder(() =>
        _client.from('chat_messages').delete().eq('user_id', userId));
  }

  /// Efface de la base les messages [removed], retirés de la fin de la
  /// conversation (édition, régénération), et ceux qui les suivent. Rien n'est
  /// réécrit : ce qui précède reste en base même si l'écran ne l'a pas chargé.
  static Future<void> deleteFrom(List<ChatMessage> removed) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      await _inOrder(() async {
        // Lu ici, après les enregistrements encore en route.
        for (final message in removed) {
          final from = _savedAt[message];
          if (from == null) continue;
          await _client
              .from('chat_messages')
              .delete()
              .eq('user_id', userId)
              .gte('created_at', from);
          return;
        }
      });
    } catch (_) {
      // Silencieux : ne pas bloquer l'UI
    }
  }
}
