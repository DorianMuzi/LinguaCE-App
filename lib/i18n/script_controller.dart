import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'locale_controller.dart';

/// Écriture dans laquelle l'app affiche le tchétchène : latin (système de
/// 1992) ou cyrillique.
enum ChechenScript {
  latin,
  cyrillic;

  /// Valeur envoyée au serveur (champ `script` de l'Edge Function `chat`) et
  /// enregistrée dans les préférences.
  String get key => name;

  static ChechenScript fromKey(String? key) => switch (key) {
        'cyrillic' => ChechenScript.cyrillic,
        _ => ChechenScript.latin,
      };
}

/// Contrôle l'écriture choisie (latin / cyrillique) et la persiste.
///
/// Latin par défaut : LinguaCE est né pour porter l'écriture latine du
/// tchétchène. Instance globale : [scriptController]. Même patron que
/// [LocaleController] et [ThemeController].
///
/// Pour l'instant, ce réglage pilote l'écriture des réponses de Naxçi : le
/// serveur convertit ce que le modèle écrit en cyrillique.
class ScriptController extends ValueNotifier<ChechenScript> {
  ScriptController() : super(ChechenScript.latin);

  static const _key = 'chechen_script';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = ChechenScript.fromKey(prefs.getString(_key));
    } catch (_) {
      value = ChechenScript.latin;
    }
  }

  Future<void> setScript(ChechenScript script) async {
    if (script == value) return;
    value = script;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, script.key);
    } catch (_) {
      // Persistance best-effort
    }
  }
}

/// Instance globale partagée par toute l'app.
final scriptController = ScriptController();

/// Le choix d'écriture n'est proposé que lorsque l'interface est en tchétchène.
bool get scriptChoiceAvailable => localeController.value == 'CE';

/// Écriture réellement demandée au serveur : le choix enregistré avec
/// l'interface en tchétchène, le latin avec les autres langues (où le réglage
/// est masqué, on ne doit pas rester bloqué sur un ancien choix).
ChechenScript get effectiveScript =>
    scriptChoiceAvailable ? scriptController.value : ChechenScript.latin;
