import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/design/lingua_theme.dart';
import 'package:lingua_ce/i18n/app_strings.dart';
import 'package:lingua_ce/i18n/locale_controller.dart';
import 'package:lingua_ce/i18n/script_controller.dart';
import 'package:lingua_ce/models/models.dart';
import 'package:lingua_ce/services/claude_service.dart';
import 'package:lingua_ce/widgets/app_drawer.dart';
import 'package:lingua_ce/widgets/script_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Réglage « Écriture du tchétchène » (latin / cyrillique) : le choix est
/// conservé, envoyé au serveur de chat, et proposé dans le profil et le tiroir.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    scriptController.value = ChechenScript.latin;
    localeController.value = 'FR';
  });

  group('ScriptController', () {
    test('le latin est l\'écriture par défaut', () {
      expect(ScriptController().value, ChechenScript.latin);
    });

    test('fromKey : « cyrillic » est reconnu, tout le reste donne le latin', () {
      expect(ChechenScript.fromKey('cyrillic'), ChechenScript.cyrillic);
      expect(ChechenScript.fromKey('latin'), ChechenScript.latin);
      expect(ChechenScript.fromKey(null), ChechenScript.latin);
      expect(ChechenScript.fromKey('grec'), ChechenScript.latin);
    });

    test('les clés sont celles que le serveur de chat attend', () {
      expect(ChechenScript.latin.key, 'latin');
      expect(ChechenScript.cyrillic.key, 'cyrillic');
    });

    test('le choix est conservé puis rechargé au démarrage', () async {
      final c = ScriptController();
      await c.setScript(ChechenScript.cyrillic);
      expect(c.value, ChechenScript.cyrillic);

      final reloaded = ScriptController();
      expect(reloaded.value, ChechenScript.latin); // avant load()
      await reloaded.load();
      expect(reloaded.value, ChechenScript.cyrillic);

      await reloaded.setScript(ChechenScript.latin);
      final again = ScriptController();
      await again.load();
      expect(again.value, ChechenScript.latin);
    });

    test('une valeur enregistrée illisible redonne le latin', () async {
      SharedPreferences.setMockInitialValues({'chechen_script': 'n\'importe quoi'});
      final c = ScriptController();
      await c.load();
      expect(c.value, ChechenScript.latin);
    });
  });

  group('Requête envoyée à Naxçi', () {
    final messages = [
      ChatMessage(text: 'Comment dit-on bonjour ?', isUser: true, timestamp: DateTime(2026)),
    ];

    test('le mode d\'écriture part avec la langue et le niveau', () {
      for (final s in ChechenScript.values) {
        final body = ClaudeService.buildRequestBody(
            messages: messages, language: 'FR', script: s);
        expect(body['script'], s.key);
        expect(body.keys.toSet(), {'language', 'level', 'script', 'messages'});
      }
    });

    test('sans mode, le champ `script` n\'est pas envoyé (comportement d\'avant)', () {
      final body = ClaudeService.buildRequestBody(messages: messages, language: 'FR');
      expect(body.containsKey('script'), isFalse);
      expect(body.keys.toSet(), {'language', 'level', 'messages'});
    });

    test('le client n\'envoie toujours ni modèle ni instructions', () {
      final body = ClaudeService.buildRequestBody(
          messages: messages, language: 'CE', script: ChechenScript.latin);
      for (final forbidden in ['model', 'system', 'max_tokens', 'temperature']) {
        expect(body.containsKey(forbidden), isFalse, reason: forbidden);
      }
    });
  });

  group('Textes du réglage', () {
    test('FR, EN et RU sont fournis ; l\'ordre latin puis cyrillique', () {
      for (final key in [
        'set.script', 'script.desc', 'script.latin', 'script.cyrillic', 'script.selected',
      ]) {
        final entry = debugAppStrings[key]!;
        for (final lang in ['FR', 'EN', 'RU']) {
          expect(entry[lang], isNotNull, reason: '$key $lang');
          expect(entry[lang], isNotEmpty, reason: '$key $lang');
        }
      }
      expect(ChechenScript.values.first, ChechenScript.latin);
    });

    test('les exemples sont les mots validés « Salam » / « Салам »', () {
      expect(scriptExample(ChechenScript.latin), 'Salam');
      expect(scriptExample(ChechenScript.cyrillic), 'Салам');
    });
  });

  group('Sélecteur', () {
    Future<void> pumpPicker(WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: LinguaTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showScriptPicker(context),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('propose les deux écritures avec un exemple', (tester) async {
      await pumpPicker(tester);
      expect(find.text(tr('set.script')), findsOneWidget);
      expect(find.text('Latin — Salam'), findsOneWidget);
      expect(find.text('Cyrillique — Салам'), findsOneWidget);
    });

    testWidgets('choisir le cyrillique change et conserve le réglage', (tester) async {
      await pumpPicker(tester);
      await tester.tap(find.text('Cyrillique — Салам'));
      await tester.pumpAndSettle();
      expect(scriptController.value, ChechenScript.cyrillic);
      expect(find.text(tr('script.selected', {'script': 'Cyrillique'})), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('chechen_script'), 'cyrillic');
      expect(tester.takeException(), isNull);
    });

    testWidgets('re-choisir l\'écriture actuelle ne change rien', (tester) async {
      await pumpPicker(tester);
      await tester.tap(find.text('Latin — Salam'));
      await tester.pumpAndSettle();
      expect(scriptController.value, ChechenScript.latin);
      expect(find.textContaining('sélectionné'), findsNothing);
    });
  });

  group('Réglage réservé à l\'interface tchétchène', () {
    test('hors CE, le latin est demandé même si le cyrillique est enregistré', () {
      scriptController.value = ChechenScript.cyrillic;
      for (final lang in ['FR', 'EN', 'RU']) {
        localeController.value = lang;
        expect(scriptChoiceAvailable, isFalse, reason: lang);
        expect(effectiveScript, ChechenScript.latin, reason: lang);
      }
      localeController.value = 'CE';
      expect(scriptChoiceAvailable, isTrue);
      expect(effectiveScript, ChechenScript.cyrillic);
    });

    testWidgets('le tiroir ne montre pas le réglage hors CE', (tester) async {
      final scaffoldKey = GlobalKey<ScaffoldState>();
      await tester.binding.setSurfaceSize(const Size(400, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: LinguaTheme.light(),
        home: Scaffold(key: scaffoldKey, drawer: const AppDrawer()),
      ));
      scaffoldKey.currentState!.openDrawer();
      await tester.pumpAndSettle();
      expect(find.text(tr('set.interface_lang')), findsOneWidget);
      expect(find.text(tr('set.script')), findsNothing);
    });
  });

  testWidgets('en tchétchène, le tiroir propose le réglage et ouvre le sélecteur',
      (tester) async {
    localeController.value = 'CE';
    final scaffoldKey = GlobalKey<ScaffoldState>();
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: LinguaTheme.light(),
      home: Scaffold(key: scaffoldKey, drawer: const AppDrawer()),
    ));
    scaffoldKey.currentState!.openDrawer();
    await tester.pumpAndSettle();

    await tester.tap(find.text(tr('set.script')));
    await tester.pumpAndSettle();
    // Libellé tchétchène transmis par l'auteur.
    expect(find.text('Kirillicaŋ — Салам'), findsOneWidget);
    await tester.tap(find.text('Kirillicaŋ — Салам'));
    await tester.pumpAndSettle();
    expect(scriptController.value, ChechenScript.cyrillic);
    expect(tester.takeException(), isNull);
  });
}
