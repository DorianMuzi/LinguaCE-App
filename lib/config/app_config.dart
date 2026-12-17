/// Configuration de l'application — secrets injectés au build.
///
/// Les valeurs proviennent de variables passées via `--dart-define` ou, plus
/// pratique, d'un fichier : `--dart-define-from-file=env.json`.
///
/// AUCUN secret n'est codé en dur ici : `env.json` est ignoré par git.
/// Voir `env.example.json` pour le format attendu.
class AppConfig {
  AppConfig._();

  // Aucune clé ni aucun modèle Anthropic ici, volontairement : tout ce qui
  // touche à Claude (clé, modèle, instructions de Naxçi) vit côté serveur,
  // dans l'Edge Function `chat`. Ce qui est dans l'app peut être lu par
  // quiconque l'installe.

  /// URL du projet Supabase.
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Clé publique (anon) Supabase — protégée côté serveur par les
  /// politiques RLS, donc publiable, mais externalisée par propreté.
  static const supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
