import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/design/lingua_theme.dart';
import 'package:lingua_ce/i18n/app_strings.dart';
import 'package:lingua_ce/i18n/locale_controller.dart';
import 'package:lingua_ce/services/account_service.dart';
import 'package:lingua_ce/widgets/delete_account_button.dart';

void main() {
  group('AccountService.deleteAccount', () {
    test('fichiers audio d\'abord (par lots), puis le compte', () async {
      final calls = <String>[];
      final ok = await AccountService.deleteAccount(
        recordingPaths: () async => [for (var i = 0; i < 1500; i++) '1/$i.wav'],
        removeFiles: (paths) async => calls.add('remove ${paths.length}'),
        deleteUser: () async => calls.add('delete'),
      );
      expect(ok, isTrue);
      expect(calls, ['remove 1000', 'remove 500', 'delete']);
    });

    test('sans enregistrement, aucun appel au stockage', () async {
      final calls = <String>[];
      await AccountService.deleteAccount(
        recordingPaths: () async => [],
        removeFiles: (paths) async => calls.add('remove'),
        deleteUser: () async => calls.add('delete'),
      );
      expect(calls, ['delete']);
    });

    test('si un fichier ne part pas, le compte est conservé', () async {
      var deleted = false;
      final ok = await AccountService.deleteAccount(
        recordingPaths: () async => ['1/a.wav'],
        removeFiles: (_) async => throw Exception('hors ligne'),
        deleteUser: () async => deleted = true,
      );
      expect(ok, isFalse);
      expect(deleted, isFalse);
    });
  });

  group('DeleteAccountButton', () {
    var calls = 0;
    var done = 0;

    Future<void> openDialog(WidgetTester tester, {required bool succeeds}) async {
      calls = 0;
      done = 0;
      final initial = localeController.value;
      addTearDown(() => localeController.value = initial);
      localeController.value = 'FR';
      await tester.pumpWidget(MaterialApp(
        theme: LinguaTheme.dark(),
        home: Scaffold(
          body: DeleteAccountButton(
            delete: () async {
              calls++;
              return succeeds;
            },
            onDeleted: () => done++,
          ),
        ),
      ));
      await tester.tap(find.text(tr('account.delete')));
      await tester.pumpAndSettle();
    }

    testWidgets('rien ne part sans la case cochée', (tester) async {
      await openDialog(tester, succeeds: true);
      await tester.tap(find.text(tr('common.delete')));
      await tester.pumpAndSettle();
      expect(calls, 0);

      await tester.tap(find.text(tr('common.cancel')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(calls, 0);
      expect(done, 0);
    });

    testWidgets('case cochée puis Supprimer : compte supprimé', (tester) async {
      await openDialog(tester, succeeds: true);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text(tr('common.delete')));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(done, 1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('échec : le message reste dans la fenêtre', (tester) async {
      await openDialog(tester, succeeds: false);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text(tr('common.delete')));
      await tester.pumpAndSettle();
      expect(find.text(tr('account.delete_failed')), findsOneWidget);
      expect(done, 0);
    });
  });
}
