import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design/lingua_tokens.dart';
import '../design/lingua_scale.dart';
import '../design/lingua_components.dart';
import '../design/responsive.dart';
import '../i18n/app_strings.dart';
import '../i18n/locale_controller.dart';
import '../i18n/script_controller.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/onboarding_service.dart';
import '../services/profile_service.dart';
import '../widgets/delete_account_button.dart';
import '../widgets/language_picker.dart';
import '../widgets/script_picker.dart';
import '../widgets/xp_bar.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  bool _signingOut = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadNotificationSetting();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.getOrCreateProfile();
    if (mounted) setState(() { _profile = profile; _loading = false; });
  }

  Future<void> _loadNotificationSetting() async {
    final enabled = await NotificationService.isEnabled();
    if (mounted) setState(() => _notificationsEnabled = enabled);
  }

  /// Bascule le toggle Notifications : retour visuel immédiat, puis
  /// alignement sur le résultat réel (la permission système peut être
  /// refusée à l'activation).
  Future<void> _onToggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    final ok = await NotificationService.setEnabled(value);
    if (!mounted) return;
    if (value && !ok) {
      setState(() => _notificationsEnabled = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('set.notifications_denied'))),
      );
    }
  }

  String get _username => _profile?['username'] as String? ?? 'Apprenant';
  String get _initials =>
      _username.isNotEmpty ? _username[0].toUpperCase() : 'A';
  int get _xp => _profile?['xp'] as int? ?? 0;
  int get _level => _profile?['level'] as int? ?? 1;
  int get _xpToNext => _level * 1000;
  int get _streak => ProfileService.effectiveStreak(_profile);
  int get _lessonsCompleted => _profile?['lessons_completed'] as int? ?? 0;
  String get _league =>
      ProfileService.normalizeLeague(_profile?['league'] as String?);

  Future<void> _editUsername() async {
    final t = context.tokens;
    final controller = TextEditingController(text: _username);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surfaceRaised,
        shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
        title: Text(tr('profile.edit_name'),
            style: GoogleFonts.oswald(
                color: t.textPrimary, fontSize: 18)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: tr('profile.username'),
            hintStyle: GoogleFonts.manrope(color: t.textTertiary),
            filled: true,
            fillColor: t.surfaceSunken,
            border: OutlineInputBorder(
              borderRadius: LinguaRadius.rSm,
              borderSide: BorderSide(color: t.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: LinguaRadius.rSm,
              borderSide: BorderSide(color: t.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: LinguaRadius.rSm,
              borderSide: BorderSide(color: t.accent, width: 1.5),
            ),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('common.cancel'),
                style: GoogleFonts.manrope(color: t.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(tr('common.save'),
                style: GoogleFonts.manrope(
                    color: t.accent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.isEmpty || newName == _username) return;
    await ProfileService.updateUsername(newName);
    _loadProfile();
  }

  Future<void> _signOut() async {
    final t = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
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

    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  /// Le compte n'existe plus : on arrête les rappels, on oublie la session et
  /// on revient à l'écran de connexion.
  Future<void> _afterAccountDeleted() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = tr('account.deleted');
    try {
      await NotificationService.setEnabled(false);
    } catch (_) {
      // Rappels indisponibles : cela ne doit pas bloquer la sortie.
    }
    try {
      await AuthService.signOut();
    } catch (_) {
      // Le serveur ne connaît plus ce compte ; la session locale est oubliée.
    }
    if (!navigator.mounted) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.surfaceBase,
      appBar: AppBar(
        backgroundColor: t.surfaceBase,
        bottom: const RoseStripe(),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: t.textPrimary),
          tooltip: tr('common.back'),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(tr('title.profile'),
            style: GoogleFonts.oswald(
                color: t.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        // (L'ancien bouton ⚙️ ne faisait rien : les réglages sont sur cette
        // page même. Retiré plutôt que de promettre une action absente.)
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: t.accent))
          : SingleChildScrollView(
              child: ContentClamp(
                maxWidth: 560,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildAvatar(t),
                    const SizedBox(height: 20),
                    CopilotCard(
                        child: XpBar(
                            xp: _xp, xpToNext: _xpToNext, level: _level)),
                    const SizedBox(height: 24),
                    _buildStatsGrid(),
                    const SizedBox(height: 24),
                    _buildSettingsSection(t),
                    const SizedBox(height: 20),
                    _buildLogoutButton(t),
                    const SizedBox(height: 12),
                    DeleteAccountButton(onDeleted: _afterAccountDeleted),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAvatar(LinguaTokens t) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: t.accentTint,
                shape: BoxShape.circle,
                border: Border.all(color: t.accent, width: 3),
              ),
              child: Center(
                child: Text(
                  _initials,
                  style: GoogleFonts.oswald(
                    color: t.accentStrong,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              // Pastille de 28 px, mais zone de tap de 44 px qui déborde
              // vers l'intérieur de l'avatar.
              child: Semantics(
                button: true,
                label: tr('profile.edit_name'),
                child: GestureDetector(
                  onTap: _editUsername,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 16),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: t.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: t.surfaceBase, width: 2),
                      ),
                      child: Icon(Icons.edit_rounded,
                          color: t.onAccent, size: 13),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(_username,
            style: GoogleFonts.oswald(
                color: t.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LeagueBadge(league: _league, size: 30),
            const SizedBox(width: 6),
            AccentChip(
                label: tr('progress.league', {'l': tr('league.$_league')})),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: t.surfaceSunken,
                borderRadius: LinguaRadius.rPill,
                border: Border.all(color: t.outline),
              ),
              child: Text(
                  '🔥 $_streak ${tr(_streak != 1 ? 'profile.days' : 'profile.day')}',
                  style: GoogleFonts.jetBrainsMono(
                      color: t.textSecondary, fontSize: 11)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final cols = Responsive.value(context, mobile: 2, tablet: 4, desktop: 4);
    // Chaque compteur prend le registre de ce qu'il mesure : l'or pour la
    // récompense, la flamme pour la série, le bleu pour ce qui est consulté.
    final stats = <(IconData, String, String, ChipTone)>[
      (Icons.star_rounded, '$_xp', tr('stat.xp_total'), ChipTone.reward),
      (Icons.emoji_events_rounded, '$_level', tr('stat.level'), ChipTone.reward),
      (Icons.local_fire_department_rounded, '${_streak}j', tr('stat.streak'), ChipTone.streak),
      (Icons.menu_book_rounded, '$_lessonsCompleted', tr('stat.lessons'), ChipTone.accent),
    ];
    return GridView.count(
      crossAxisCount: cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: stats
          .map((s) => StatTile(icon: s.$1, value: s.$2, label: s.$3, tone: s.$4))
          .toList(),
    );
  }

  Widget _buildSettingsSection(LinguaTokens t) {
    // Chaque ligne fait quelque chose de réel. (« Sons » a été retiré : l'app
    // n'émet aucun son, l'interrupteur ne pilotait rien.)
    Widget chevron() =>
        Icon(Icons.chevron_right_rounded, color: t.textSecondary, size: 20);
    final items = <(IconData, String, Widget, VoidCallback)>[
      // Pas de rappels locaux sur le web : la ligne y serait un leurre (elle
      // se remettait à « off » avec un faux « autorisation refusée »).
      if (!kIsWeb) (
        Icons.notifications_outlined,
        tr('set.notifications'),
        Switch(
          value: _notificationsEnabled,
          onChanged: _onToggleNotifications,
        ),
        () => _onToggleNotifications(!_notificationsEnabled),
      ),
      (
        Icons.language_outlined,
        tr('set.interface_lang'),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(LocaleController.names[localeController.value] ?? '',
              style: GoogleFonts.manrope(color: t.textSecondary, fontSize: 14)),
          chevron(),
        ]),
        () async {
          await showLanguagePicker(context);
          if (mounted) setState(() {});
        },
      ),
      if (scriptChoiceAvailable) (
        Icons.translate_rounded,
        tr('set.script'),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('script.${scriptController.value.key}'),
              style: GoogleFonts.manrope(color: t.textSecondary, fontSize: 14)),
          chevron(),
        ]),
        () async {
          await showScriptPicker(context);
          if (mounted) setState(() {});
        },
      ),
      (
        Icons.privacy_tip_outlined,
        tr('set.privacy'),
        chevron(),
        () => _showInfo(tr('set.privacy'), tr('set.privacy_body')),
      ),
      (
        Icons.help_outline_rounded,
        tr('set.help'),
        chevron(),
        () => _showInfo(tr('set.help'), tr('set.help_body')),
      ),
      (
        Icons.article_outlined,
        tr('set.licenses'),
        chevron(),
        () => showLicensePage(
            context: context, applicationName: 'LinguaCE App'),
      ),
    ];
    return CopilotCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Niveau choisi à l'onboarding : adapte les réponses de Naxçi.
          ListTile(
            leading:
                Icon(Icons.school_outlined, color: t.textSecondary, size: 20),
            title: Text(tr('set.level'),
                style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tr('onb.lvl.${OnboardingService.level.key}'),
                    style: GoogleFonts.manrope(
                        color: t.textSecondary, fontSize: 14)),
                Icon(Icons.chevron_right_rounded,
                    color: t.textSecondary, size: 20),
              ],
            ),
            onTap: _pickLevel,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          Divider(height: 1, color: t.outlineSubtle, indent: 52),
          ...items.asMap().entries.map((e) {
          final (icon, label, trailing, onTap) = e.value;
          final isLast = e.key == items.length - 1;
          return Column(
            children: [
              ListTile(
                leading: Icon(icon, color: t.textSecondary, size: 20),
                title: Text(label,
                    style:
                        GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
                trailing: trailing,
                onTap: onTap,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              if (!isLast)
                Divider(height: 1, color: t.outlineSubtle, indent: 52),
            ],
          );
        }),
        ],
      ),
    );
  }

  /// Panneau d'information simple (Confidentialité, Aide).
  Future<void> _showInfo(String title, String body) {
    final t = context.tokens;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: t.surfaceRaised,
      builder: (_) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title,
                    style: GoogleFonts.oswald(
                        color: t.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              SelectableText(body,
                  style: GoogleFonts.manrope(
                      color: t.textSecondary, fontSize: 14, height: 1.55)),
            ],
          ),
        ),
      ),
    );
  }

  /// Change le niveau d'apprentissage (mêmes choix qu'à l'onboarding).
  Future<void> _pickLevel() async {
    final picked = await showDialog<LearnerLevel>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('set.level')),
        children: [
          for (final level in LearnerLevel.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, level),
              child: Row(
                children: [
                  Expanded(child: Text(tr('onb.lvl.${level.key}'))),
                  if (level == OnboardingService.level)
                    Icon(Icons.check_rounded,
                        color: ctx.tokens.accent, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked == null || picked == OnboardingService.level) return;
    await OnboardingService.setLevel(picked);
    if (mounted) setState(() {});
  }

  Widget _buildLogoutButton(LinguaTokens t) {
    // Annoncé comme bouton ; pendant la déconnexion, le spinner remplace le
    // texte, donc le libellé est fourni explicitement.
    return Semantics(
      button: true,
      enabled: !_signingOut,
      label: _signingOut ? tr('profile.logout_btn') : null,
      child: _logoutBody(t),
    );
  }

  Widget _logoutBody(LinguaTokens t) {
    return GestureDetector(
      onTap: _signingOut ? null : _signOut,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: t.surfaceRaised,
          borderRadius: LinguaRadius.rMd,
          border: Border.all(color: t.danger.withValues(alpha: 0.4)),
        ),
        child: _signingOut
            ? Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: t.danger),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, color: t.danger, size: 18),
                  const SizedBox(width: 8),
                  Text(tr('profile.logout_btn'),
                      style: GoogleFonts.manrope(
                          color: t.danger,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
                ],
              ),
      ),
    );
  }
}
