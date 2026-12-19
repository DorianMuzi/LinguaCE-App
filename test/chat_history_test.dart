import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lingua_ce/models/models.dart';
import 'package:lingua_ce/services/chat_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  Map<String, dynamic> row(String content, String role, String createdAt) =>
      {'content': content, 'role': role, 'created_at': createdAt};

  test('les lignes reçues (récentes d\'abord) sortent en ordre chronologique',
      () {
    final messages = ChatService.messagesFromNewestRows([
      row('réponse récente', 'assistant', '2026-12-18T10:00:02+00:00'),
      row('question récente', 'user', '2026-12-18T10:00:01+00:00'),
      row('message ancien', 'user', '2026-12-01T09:00:00+00:00'),
    ]);

    expect(messages.map((m) => m.text),
        ['message ancien', 'question récente', 'réponse récente']);
    expect(messages.map((m) => m.isUser), [true, true, false]);
    expect(messages.first.timestamp, DateTime.utc(2026, 12, 1, 9));
  });

  test('un historique vide reste vide', () {
    expect(ChatService.messagesFromNewestRows([]), isEmpty);
  });

  group('écritures', () {
    late List<http.BaseRequest> requests;
    late SupabaseClient client;
    var inserted = 0;

    ChatMessage message(String text, {bool isUser = true}) =>
        ChatMessage(text: text, isUser: isUser, timestamp: DateTime(2026));

    List<String> deletions() => [
          for (final r in requests)
            if (r.method == 'DELETE') r.url.queryParameters['created_at'] ?? ''
        ];

    setUp(() {
      requests = [];
      inserted = 0;
      client = SupabaseClient(
        'http://localhost',
        'cle-de-test',
        authOptions: const AuthClientOptions(
            autoRefreshToken: false, authFlowType: AuthFlowType.implicit),
        httpClient: MockClient((request) async {
          requests.add(request);
          // Le chargement échoue ; les écritures passent.
          if (request.method == 'GET') {
            return http.Response('{"message":"hors ligne"}', 500,
                request: request);
          }
          if (request.method == 'POST') {
            inserted++;
            return http.Response(
              jsonEncode(
                  {'created_at': '2026-12-19T10:00:0$inserted.123456+00:00'}),
              201,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          return http.Response('', 204, request: request);
        }),
      );
      ChatService.debugClient = client;
      ChatService.debugUserId = 'moi';
    });

    tearDown(() async {
      ChatService.debugClient = null;
      ChatService.debugUserId = null;
      await client.dispose();
    });

    test('après un chargement raté, l\'ancien historique n\'est pas effacé',
        () async {
      expect(await ChatService.loadMessages(), isEmpty);
      final welcome = message('accueil', isUser: false);
      final question = message('question');
      final reply = message('réponse', isUser: false);
      // Sans attendre : la suppression doit passer après les enregistrements.
      ChatService.saveMessage(question);
      ChatService.saveMessage(reply);
      await ChatService.deleteFrom([welcome, question, reply]);

      // Une seule suppression, à partir du premier message enregistré, avec
      // la date exacte de la base.
      expect(deletions(), ['gte.2026-12-19T10:00:01.123456+00:00']);
      expect(requests.last.method, 'DELETE');
      expect(requests.where((r) => r.method == 'POST'), hasLength(2));
    });

    test('rien à effacer en base : aucune requête', () async {
      await ChatService.deleteFrom([message('accueil', isUser: false)]);
      expect(requests, isEmpty);
    });

    test('un message chargé est effacé à partir de sa date', () async {
      final loaded = ChatService.messagesFromNewestRows(
          [row('ancien', 'user', '2026-12-01T09:00:00+00:00')]);
      await ChatService.deleteFrom(loaded);
      expect(deletions(), ['gte.2026-12-01T09:00:00+00:00']);
    });
  });
}
