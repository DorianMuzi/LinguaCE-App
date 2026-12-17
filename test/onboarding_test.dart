import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/design/lingua_theme.dart';
import 'package:lingua_ce/i18n/app_strings.dart';
import 'package:lingua_ce/models/models.dart';
import 'package:lingua_ce/screens/onboarding_screen.dart';
import 'package:lingua_ce/services/claude_service.dart';
import 'package:lingua_ce/services/onboarding_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OnboardingService', () {
    test('valeurs par défaut : pas fait, débutant', () async {
      SharedPreferences.setMockInitialValues({});
      await OnboardingService.load();
      expect(OnboardingService.done, isFalse);
      expect(OnboardingService.level, LearnerLevel.beginner);
    });

    test('complete() persiste le niveau et le marqueur', () async {
      SharedPreferences.setMockInitialValues({});
      await OnboardingService.load();
      await OnboardingService.complete(LearnerLevel.advanced);

      // Relecture « à froid », comme au prochain lancement.
      await OnboardingService.load();
      expect(OnboardingService.done, isTrue);
      expect(OnboardingService.level, LearnerLevel.advanced);
    });

    test('valeur persistée inconnue : repli sur débutant', () async {
      SharedPreferences.setMockInitialValues({'learner_level': 'expert'});
      await OnboardingService.load();
      expect(OnboardingService.level, LearnerLevel.beginner);
    });
  });

  group('Naxçi — requête envoyée au serveur', () {
    ChatMessage msg(String text, {required bool user}) =>
        ChatMessage(text: text, isUser: user, timestamp: DateTime(2026));

    test('seuls langue, niveau et messages partent : ni modèle ni instructions',
        () {
      final body = ClaudeService.buildRequestBody(
        messages: [msg('Salam', user: true)],
        language: 'CE',
        level: LearnerLevel.advanced,
      );
      expect(body.keys.toSet(), {'language', 'level', 'messages'});
      expect(body['language'], 'CE');
      expect(body['level'], 'advanced');
      expect(body['messages'], [
        {'role': 'user', 'content': 'Salam'},
      ]);
    });

    test('chaque niveau part sous la clé que le serveur attend', () {
      final keys = LearnerLevel.values
          .map((l) => ClaudeService.buildRequestBody(
                messages: [msg('x', user: true)],
                language: 'FR',
                level: l,
              )['level'])
          .toList();
      expect(keys, ['beginner', 'intermediate', 'advanced']);
    });

    test('fenêtre de 16 messages, et le premier est toujours celui du user', () {
      final history = [
        for (var i = 0; i < 40; i++)
          msg('m$i', user: i.isEven),
      ];
      final sent = ClaudeService.buildRequestBody(
        messages: history,
        language: 'FR',
      )['messages'] as List;
      expect(sent.length, lessThanOrEqualTo(16));
      expect((sent.first as Map)['role'], 'user');
      expect((sent.last as Map)['content'], 'm39');
    });

    test('un message d\'accueil seul ne part pas', () {
      expect(
        () => ClaudeService.buildRequestBody(
          messages: [msg('Marşalla!', user: false)],
          language: 'FR',
        ),
        throwsException,
      );
    });

    test('le code public ne contient plus la table de translittération', () {
      // Les instructions de Naxçi, qui la contenaient, vivent côté serveur
      // (dépôt privé). Ce garde-fou empêche leur retour dans l'app.
      final leaks = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) {
        final src = f.readAsStringSync();
        return src.contains('COMBINAISONS PRIORITAIRES') ||
            src.contains('TRANSLITTÉRATION OFFICIELLE');
      }).map((f) => f.path).toList();
      expect(leaks, isEmpty);
    });
  });

  group('i18n', () {
    test('toutes les clés d\'onboarding existent', () {
      final keys = [
        'onb.next', 'onb.back', 'onb.start',
        for (final s in ['p1', 'p2', 'p3', 'p4']) ...['onb.${s}_title'],
        'onb.p1_body', 'onb.p2_body', 'onb.p3_body', 'onb.p4_body',
        'onb.p4_switch', 'set.level',
        for (final l in LearnerLevel.values) ...[
          'onb.lvl.${l.key}',
          'onb.lvl.${l.key}_desc',
        ],
      ];
      for (final k in keys) {
        expect(tr(k), isNot(k), reason: 'clé manquante : $k');
      }
    });
  });

  group('OnboardingScreen', () {
    Future<void> pump(WidgetTester tester, {required bool reminder}) async {
      SharedPreferences.setMockInitialValues({});
      await OnboardingService.load();
      await tester.binding.setSurfaceSize(const Size(400, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: LinguaTheme.dark(),
        home: OnboardingScreen(showReminderStep: reminder),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.text(tr('onb.next')));
      await tester.pumpAndSettle();
    }

    testWidgets('parcours : niveau choisi et étape rappel', (tester) async {
      await pump(tester, reminder: true);
      expect(find.text(tr('onb.p1_title')), findsOneWidget);
      expect(find.text(tr('onb.back')), findsNothing);

      await next(tester);
      expect(find.text(tr('onb.p2_title')), findsOneWidget);
      expect(find.text(tr('onb.back')), findsOneWidget);

      await next(tester);
      expect(find.text(tr('onb.p3_title')), findsOneWidget);
      await tester.tap(find.text(tr('onb.lvl.intermediate')));
      await tester.pumpAndSettle();

      await next(tester);
      expect(find.text(tr('onb.p4_title')), findsOneWidget);
      expect(find.text(tr('onb.start')), findsOneWidget);

      // Retour arrière : le choix de niveau est conservé (une seule coche,
      // sur la carte « intermédiaire »).
      await tester.tap(find.text(tr('onb.back')));
      await tester.pumpAndSettle();
      final check = find.byIcon(Icons.check_circle_rounded);
      expect(check, findsOneWidget);
      final cardOfCheck = find.ancestor(of: check, matching: find.byType(Row));
      expect(
        find.descendant(
            of: cardOfCheck.first,
            matching: find.text(tr('onb.lvl.intermediate'))),
        findsOneWidget,
      );
    });

    testWidgets('sans étape rappel (web) : 3 étapes', (tester) async {
      await pump(tester, reminder: false);
      await next(tester);
      await next(tester);
      expect(find.text(tr('onb.p3_title')), findsOneWidget);
      expect(find.text(tr('onb.start')), findsOneWidget);
      expect(find.text(tr('onb.p4_title')), findsNothing);
    });
  });
}
