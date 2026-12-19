import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lingua_ce/design/bundled_fonts.dart';

/// Si un écran demande une famille ou une graisse absente de l'application,
/// ce test le dit : le téléchargement au lancement est interdit.
void main() {
  const weights = {
    'w100': 'Thin',
    'w200': 'ExtraLight',
    'w300': 'Light',
    'w400': 'Regular',
    'normal': 'Regular',
    'w500': 'Medium',
    'w600': 'SemiBold',
    'w700': 'Bold',
    'bold': 'Bold',
    'w800': 'ExtraBold',
    'w900': 'Black',
  };

  /// Arguments de l'appel qui commence à `open` (parenthèses équilibrées).
  String call(String source, int open) {
    var depth = 0;
    for (var i = open; i < source.length; i++) {
      if (source[i] == '(') depth++;
      if (source[i] == ')' && --depth == 0) return source.substring(open, i);
    }
    return source.substring(open);
  }

  test('chaque police demandée par le code est embarquée', () {
    final wanted = <String, String>{};
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in sources) {
      final source = file.readAsStringSync();
      for (final m in RegExp(r'GoogleFonts\.(\w+)\(').allMatches(source)) {
        final name = m[1]!;
        final family = name[0].toUpperCase() + name.substring(1);
        final args = call(source, m.end - 1);
        final asked = [
          for (final w in RegExp(r'FontWeight\.(\w+)').allMatches(args))
            weights[w[1]]!,
        ];
        // Sans graisse indiquée, c'est la graisse normale.
        if (!args.contains('fontWeight:')) asked.add('Regular');
        for (final weight in asked) {
          wanted['$family-$weight.ttf'] = file.path;
        }
      }
    }

    expect(wanted, isNotEmpty);
    final missing = [
      for (final e in wanted.entries)
        if (!File('$bundledFontsDir/${e.key}').existsSync())
          '${e.key} (${e.value})',
    ];
    expect(missing, isEmpty);
  });

  testWidgets('les licences des polices sont enregistrées', (tester) async {
    useBundledFonts();
    expect(GoogleFonts.config.allowRuntimeFetching, isFalse);

    final names = <String>[];
    await tester.runAsync(() async {
      await for (final entry in LicenseRegistry.licenses) {
        if (entry.paragraphs.any((p) => p.text.contains('Font'))) {
          names.addAll(entry.packages);
        }
      }
    });
    expect(
        names,
        containsAll(
            ['Cormorant Garamond', 'JetBrains Mono', 'Manrope', 'Oswald']));
  });

  testWidgets('les polices se chargent sans réseau', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.runAsync(() async {
      await GoogleFonts.pendingFonts([
        GoogleFonts.manrope(),
        GoogleFonts.manrope(fontWeight: FontWeight.w700),
        GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w600),
        GoogleFonts.oswald(fontWeight: FontWeight.w600),
        GoogleFonts.cormorantGaramond(fontWeight: FontWeight.w700),
      ]);
    });
  });
}
