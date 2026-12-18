import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_ce/design/lingua_theme.dart';
import 'package:lingua_ce/i18n/app_strings.dart';
import 'package:lingua_ce/screens/age_gate.dart';
import 'package:lingua_ce/services/age_service.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required AgeBand? band,
    Future<AgeBand?> Function(int, int)? save,
    Future<bool> Function()? delete,
    VoidCallback? onLeave,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: LinguaTheme.dark(),
      home: AgeGate(
        builder: (naxci) => Text(naxci ? 'app avec Naxçi' : 'app sans Naxçi'),
        fetch: () async => band,
        save: save ?? (_, __) async => AgeBand.ok,
        deleteAccount: delete ?? () async => true,
        leave: (_) async => onLeave?.call(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, int index, String value) async {
    await tester.tap(find.byType(DropdownButton<int>).at(index));
    await tester.pumpAndSettle();
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  test('le serveur ne connaît que quatre tranches', () {
    expect(AgeService.parse('unknown'), AgeBand.unknown);
    expect(AgeService.parse('under13'), AgeBand.under13);
    expect(AgeService.parse('under15'), AgeBand.under15);
    expect(AgeService.parse('ok'), AgeBand.ok);
    expect(AgeService.parse('adulte'), isNull);
    expect(AgeService.parse(null), isNull);
  });

  testWidgets('15 ans et plus : tout est ouvert', (tester) async {
    await pump(tester, band: AgeBand.ok);
    expect(find.text('app avec Naxçi'), findsOneWidget);
  });

  testWidgets('13-14 ans : sans Naxçi', (tester) async {
    await pump(tester, band: AgeBand.under15);
    expect(find.text('app sans Naxçi'), findsOneWidget);
  });

  testWidgets('serveur injoignable : on entre, le serveur garde la main',
      (tester) async {
    await pump(tester, band: null);
    expect(find.text('app avec Naxçi'), findsOneWidget);
  });

  testWidgets('âge inconnu : question neutre, puis confirmation',
      (tester) async {
    (int, int)? saved;
    await pump(tester, band: AgeBand.unknown, save: (year, month) async {
      saved = (year, month);
      return AgeBand.under15;
    });

    // Rien de présélectionné, aucun seuil annoncé.
    expect(find.textContaining('13'), findsNothing);
    expect(find.textContaining('15'), findsNothing);
    await tester.tap(find.text(tr('common.continue')));
    await tester.pumpAndSettle();
    expect(saved, isNull);

    final year = DateTime.now().year - 2;
    await choose(tester, 0, '3');
    await choose(tester, 1, '$year');
    await tester.tap(find.text(tr('common.continue')));
    await tester.pumpAndSettle();
    expect(find.text(tr('age.confirm', {'m': '3', 'y': '$year'})),
        findsOneWidget);
    await tester.tap(find.text(tr('common.continue')).last);
    await tester.pumpAndSettle();

    expect(saved, (year, 3));
    expect(find.text('app sans Naxçi'), findsOneWidget);
  });

  testWidgets('enregistrement en échec : on reste sur la question',
      (tester) async {
    await pump(tester, band: AgeBand.unknown, save: (_, __) async => null);
    await choose(tester, 0, '1');
    await choose(tester, 1, '${DateTime.now().year - 1}');
    await tester.tap(find.text(tr('common.continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr('common.continue')).last);
    await tester.pumpAndSettle();
    expect(find.text(tr('age.error')), findsOneWidget);
  });

  testWidgets('moins de 13 ans : bloqué, suppression seulement après accord',
      (tester) async {
    var deleted = 0;
    var left = 0;
    await pump(tester,
        band: AgeBand.under13,
        delete: () async {
          deleted++;
          return true;
        },
        onLeave: () => left++);

    expect(find.text(tr('age.blocked')), findsOneWidget);
    await tester.tap(find.text(tr('age.delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr('common.cancel')));
    await tester.pumpAndSettle();
    expect(deleted, 0);

    await tester.tap(find.text(tr('age.delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr('common.delete')));
    await tester.pumpAndSettle();
    expect(deleted, 1);
    expect(left, 1);
  });

  testWidgets('écrans d\'âge : cibles tactiles accessibles', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final band in [AgeBand.unknown, AgeBand.under13]) {
      await pump(tester, band: band);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });
}
