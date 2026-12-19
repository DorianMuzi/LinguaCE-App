import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/services/chat_service.dart';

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
}
