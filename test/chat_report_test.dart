import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/design/lingua_theme.dart';
import 'package:lingua_ce/i18n/app_strings.dart';
import 'package:lingua_ce/models/models.dart';
import 'package:lingua_ce/screens/chat_screen.dart';
import 'package:lingua_ce/services/report_service.dart';
import 'package:lingua_ce/widgets/report_sheet.dart';

ChatMessage _msg(String text, {bool user = false}) =>
    ChatMessage(text: text, isUser: user, timestamp: DateTime(2026));

void main() {
  group('reportableQuestion', () {
    final messages = [
      _msg('Accueil'),
      _msg('Bonjour', user: true),
      _msg('Salut !'),
      _msg('⚠️ Erreur : hors ligne'),
    ];

    test('une réponse de Naxçi porte la question qui la précède', () {
      expect(reportableQuestion(messages, 2), 'Bonjour');
    });

    test('ni l\'accueil, ni l\'utilisateur, ni une erreur ne se signalent', () {
      expect(reportableQuestion(messages, 0), isNull);
      expect(reportableQuestion(messages, 1), isNull);
      expect(reportableQuestion(messages, 3), isNull);
    });
  });

  group('ReportService.buildChatRow', () {
    test('question, réponse, motif et contexte ; rien d\'autre', () {
      final row = ReportService.buildChatRow(
        question: 'Bonjour',
        reply: 'Salut !',
        category: ChatReportCategory.inappropriate,
        comment: '  choquant  ',
        language: 'FR',
        script: 'latin',
      );
      expect(row, {
        'question': 'Bonjour',
        'reply': 'Salut !',
        'category': 'inappropriate',
        'comment': 'choquant',
        'interface_language': 'FR',
        'script': 'latin',
      });
    });

    test('textes trop longs coupés sans casser un emoji', () {
      final row = ReportService.buildChatRow(
        question: 'q' * 5000,
        reply: '😀' * 9000,
        category: ChatReportCategory.other,
      );
      expect((row['question'] as String).length, ReportService.maxQuestion);
      final reply = row['reply'] as String;
      expect(reply.runes.length, ReportService.maxReply);
      expect(reply.runes.every((r) => r == '😀'.runes.single), isTrue);
    });

    test('les motifs correspondent à la contrainte SQL', () {
      expect(ChatReportCategory.values.map((c) => c.key),
          ['inappropriate', 'wrong', 'other']);
    });
  });

  testWidgets('la feuille montre ce qui part et envoie le motif choisi',
      (tester) async {
    ChatReportCategory? got;
    await tester.pumpWidget(MaterialApp(
      theme: LinguaTheme.dark(),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => showChatReportSheet(context,
                  question: 'Ma question',
                  reply: 'Sa réponse',
                  submit: (category, _) async {
                    got = category;
                    return true;
                  }),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Ma question'), findsOneWidget);
    expect(find.text('Sa réponse'), findsOneWidget);
    await tester.tap(find.text(tr('report.send')));
    await tester.pumpAndSettle();

    // « Contenu inapproprié » est le premier motif, donc présélectionné.
    expect(got, ChatReportCategory.inappropriate);
    expect(find.text(tr('report.chat_thanks')), findsOneWidget);
  });
}
