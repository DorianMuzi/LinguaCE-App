import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design/lingua_components.dart';
import '../main.dart' show themeController;
import '../design/lingua_tokens.dart';
import '../design/lingua_scale.dart';
import '../i18n/app_strings.dart';
import '../i18n/script_controller.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../screens/auth_screen.dart';
import '../screens/dictionary_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/studio_screen.dart';
import '../services/lexeme_audio.dart';
import 'language_picker.dart';
import 'script_picker.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  Map<String, dynamic>? _profile;
  bool _isRecorder = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadRecorder();
  }

  /// Le Studio n'apparaît qu'aux enregistreurs (locuteurs natifs inscrits).
  Future<void> _loadRecorder() async {
    final ok = await RecordingService.isRecorder();
    if (mounted && ok) setState(() => _isRecorder = true);
  }

  Future<void> _loadProfile() async {
    try {
      final p = await ProfileService.getOrCreateProfile();
      if (mounted) setState(() => _profile = p);
    } catch (_) {}
  }

  String get _username => _profile?['username'] as String? ?? 'Apprenant';
  int get _level => _profile?['level'] as int? ?? 1;
  String get _league =>
      ProfileService.normalizeLeague(_profile?['league'] as String?);
  String get _initials =>
      _username.isNotEmpty ? _username[0].toUpperCase() : 'A';

  /// Ferme le drawer et renvoie le Navigator de l'app.
  ///
  /// Une fois le drawer fermé, SON `context` est démonté : tout ce qui suit
  /// (boîte de dialogue, navigation, `mounted`) doit passer par le Navigator,
  /// qui, lui, reste en vie. C'était la cause des boutons « morts » :
  /// Déconnexion s'arrêtait sur `!mounted`, Fermer (À propos) plantait.
  NavigatorState _closeDrawer() {
    final navigator = Navigator.of(context);
    navigator.pop();
    return navigator;
  }

  /// Partage : copie le lien de l'app dans le presse-papier + confirmation.
  Future<void> _shareApp() async {
    final messenger = ScaffoldMessenger.of(context);
    final t = context.tokens;
    Navigator.pop(context); // ferme le drawer
    await Clipboard.setData(const ClipboardData(
      text: 'LinguaCE — noxçiyŋ mott jamabe 📚\n'
          'https://github.com/LinguaCE/LinguaCE-App',
    ));
    messenger.showSnackBar(SnackBar(
      content: Text(tr('chat.copied'),
          style: GoogleFonts.manrope(color: Colors.white)),
      backgroundColor: t.accentStrong,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rMd),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _signOut() async {
    final t = context.tokens;
    final navigator = _closeDrawer();
    final confirmed = await showDialog<bool>(
      context: navigator.context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surfaceRaised,
        shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
        title: Text(tr('profile.logout_q'),
            style: GoogleFonts.oswald(
                color: t.textPrimary, fontSize: 18)),
        content: Text(tr('profile.logout_desc'),
            style: GoogleFonts.manrope(color: t.textSecondary, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('common.cancel'),
                style: GoogleFonts.manrope(color: t.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('profile.logout'),
                style: GoogleFonts.manrope(
                    color: t.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed != true || !navigator.mounted) return;
    await AuthService.signOut();
    if (!navigator.mounted) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  void _showAbout() {
    final t = context.tokens;
    final navigator = _closeDrawer();
    showDialog(
      context: navigator.context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: t.surfaceRaised,
        shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
        title: LinguaWordmark(
            style: GoogleFonts.oswald(
                fontSize: 20, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('about.version'),
                style:
                    GoogleFonts.jetBrainsMono(color: t.accent, fontSize: 12)),
            const SizedBox(height: 12),
            Text(
              tr('about.desc'),
              style: GoogleFonts.manrope(
                  color: t.textSecondary, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              tr('about.made'),
              style: GoogleFonts.manrope(
                  color: t.textTertiary, fontSize: 12, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('common.close'),
                style: GoogleFonts.manrope(color: t.accent)),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker() {
    final navigator = _closeDrawer();
    showLanguagePicker(navigator.context);
  }

  void _showScriptPicker() {
    final navigator = _closeDrawer();
    showScriptPicker(navigator.context);
  }

  void _toggleTheme(bool dark) =>
      themeController.setMode(dark ? ThemeMode.dark : ThemeMode.light);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Drawer(
      backgroundColor: t.surfaceBase,
      child: SafeArea(
        child: Column(
          children: [
            // ── En-tête ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinguaWordmark(
                      style: GoogleFonts.oswald(
                          fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(tr('drawer.tagline'),
                      style: GoogleFonts.jetBrainsMono(
                          color: t.textSecondary,
                          fontSize: 11,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: t.surfaceRaised,
                      borderRadius: LinguaRadius.rMd,
                      border: Border.all(color: t.outlineSubtle),
                      boxShadow: t.shadowSm,
                    ),
                    child: Row(children: [
                      _Avatar(initials: _initials, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_username,
                                style: GoogleFonts.manrope(
                                    color: t.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            Text(
                              tr('drawer.profile_meta', {
                                'emoji': ProfileService.leagueEmoji(_league),
                                'l': '$_level',
                                'league': tr('league.$_league'),
                              }),
                              style: GoogleFonts.jetBrainsMono(
                                  color: t.accent, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: t.outlineSubtle),

            // ── Items ────────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerItem(
                    icon: Icons.home_outlined,
                    label: tr('drawer.home'),
                    onTap: () => Navigator.pop(context),
                  ),
                  _DrawerItem(
                    icon: Icons.menu_book_outlined,
                    label: tr('dict.title'),
                    onTap: () => _closeDrawer().push(MaterialPageRoute(
                        builder: (_) => const DictionaryScreen())),
                  ),
                  if (_isRecorder)
                    _DrawerItem(
                      icon: Icons.mic_none_rounded,
                      label: tr('studio.title'),
                      onTap: () => _closeDrawer().push(MaterialPageRoute(
                          builder: (_) => const StudioScreen())),
                    ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    label: tr('drawer.about'),
                    onTap: _showAbout,
                  ),
                  _DrawerItem(
                    icon: Icons.language_outlined,
                    label: tr('set.interface_lang'),
                    onTap: _showLanguagePicker,
                  ),
                  if (scriptChoiceAvailable)
                    _DrawerItem(
                      icon: Icons.translate_rounded,
                      label: tr('set.script'),
                      onTap: _showScriptPicker,
                    ),
                  _DrawerItem(
                    icon: t.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    label: tr('drawer.theme'),
                    // Couleurs du thème (pouce blanc sur piste bleue) : un
                    // `activeColor` local rendait le pouce invisible.
                    trailing: Switch(
                      value: t.isDark,
                      onChanged: _toggleTheme,
                    ),
                    // Toute la ligne bascule, pas seulement l'interrupteur.
                    onTap: () => _toggleTheme(!t.isDark),
                  ),
                  if (!kIsWeb) // pas de rappels locaux sur le web
                  _DrawerItem(
                    icon: Icons.notifications_outlined,
                    label: tr('set.notifications'),
                    onTap: () {
                      // Le réglage (toggle + permission) vit dans Profil —
                      // évite un doublon d'état avec NotificationService.
                      _closeDrawer().push(MaterialPageRoute(
                          builder: (_) => const ProfileScreen()));
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.share_outlined,
                    label: tr('drawer.share'),
                    onTap: _shareApp,
                  ),
                ],
              ),
            ),

            // ── Bouton déconnexion ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Semantics(
                button: true,
                child: GestureDetector(
                onTap: _signOut,
                child: Container(
                  width: double.infinity,
                  // 14 + 20 (texte) + 14 ≥ 44 px de cible
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: t.surfaceRaised,
                    borderRadius: LinguaRadius.rMd,
                    border: Border.all(
                        color: t.danger.withValues(alpha: 0.4), width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, color: t.danger, size: 16),
                      const SizedBox(width: 8),
                      Text(tr('profile.logout_btn'),
                          style: GoogleFonts.manrope(
                              color: t.danger,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text('LinguaCE App v1.0.0',
                  style: GoogleFonts.jetBrainsMono(
                      color: t.textTertiary, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets helpers ──────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListTile(
      leading: Icon(icon, color: t.textSecondary, size: 20),
      title: Text(label,
          style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  final double size;

  const _Avatar({required this.initials, required this.size});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: t.accentTint,
        shape: BoxShape.circle,
        border: Border.all(color: t.accent, width: 2),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.oswald(
            color: t.accentStrong,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
