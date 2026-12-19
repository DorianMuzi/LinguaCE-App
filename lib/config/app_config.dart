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

  /// Bouton « Continuer avec Google », caché tant que ce fournisseur n'est
  /// pas activé dans Supabase. L'activer : `--dart-define=GOOGLE_SIGN_IN=true`,
  /// après avoir prévu le lien de retour vers l'application Android.
  static const googleSignIn = bool.fromEnvironment('GOOGLE_SIGN_IN');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
