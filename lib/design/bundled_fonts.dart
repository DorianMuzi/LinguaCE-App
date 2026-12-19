import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dossier des polices embarquées (`Famille-Graisse.ttf` + licences OFL).
const bundledFontsDir = 'assets/google_fonts';

const _licenses = {
  'Cormorant Garamond': 'OFL-cormorantgaramond.txt',
  'JetBrains Mono': 'OFL-jetbrainsmono.txt',
  'Manrope': 'OFL-manrope.txt',
  'Oswald': 'OFL-oswald.txt',
};

/// Les polices viennent de l'application : aucun appel à Google Fonts, donc
/// aucune adresse IP transmise à Google. Leurs licences rejoignent celles
/// des paquets. Appeler une seule fois, au démarrage.
void useBundledFonts() {
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final font in _licenses.entries) {
      yield LicenseEntryWithLineBreaks(
        [font.key],
        await rootBundle.loadString('$bundledFontsDir/${font.value}'),
      );
    }
  });
}
