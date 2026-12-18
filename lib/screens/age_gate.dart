import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design/lingua_components.dart';
import '../design/lingua_scale.dart';
import '../design/lingua_tokens.dart';
import '../i18n/app_strings.dart';
import '../services/age_service.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

/// Passage obligé avant l'application : demande une fois le mois et l'année de
/// naissance, bloque les moins de 13 ans et ferme Naxçi aux moins de 15 ans.
///
/// Si le serveur ne répond pas, on laisse entrer : le chat et le classement
/// sont de toute façon contrôlés côté serveur. Les fonctions sont injectables
/// pour les tests.
class AgeGate extends StatefulWidget {
  final Widget Function(bool naxciAllowed) builder;
  final Future<AgeBand?> Function() fetch;
  final Future<AgeBand?> Function(int year, int month) save;
  final Future<bool> Function() deleteAccount;
  final Future<void> Function(BuildContext context) leave;

  const AgeGate({
    super.key,
    required this.builder,
    this.fetch = AgeService.fetch,
    this.save = AgeService.save,
    this.deleteAccount = AgeService.deleteAccount,
    this.leave = _signOutToAuth,
  });

  static Future<void> _signOutToAuth(BuildContext context) async {
    final navigator = Navigator.of(context);
    try {
      await AuthService.signOut();
    } catch (_) {
      // Compte déjà supprimé : la session locale est tout de même oubliée.
    }
    if (!navigator.mounted) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  @override
  State<AgeGate> createState() => _AgeGateState();
}

class _AgeGateState extends State<AgeGate> {
  bool _loading = true;
  AgeBand? _band;

  @override
  void initState() {
    super.initState();
    widget.fetch().then((band) {
      if (!mounted) return;
      setState(() {
        _band = band;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (_loading) {
      return Scaffold(
        backgroundColor: t.surfaceBase,
        body: Center(child: CircularProgressIndicator(color: t.accent)),
      );
    }
    return switch (_band) {
      AgeBand.unknown => _AgeQuestion(
          save: widget.save,
          onSaved: (band) => setState(() => _band = band),
          onLeave: () => widget.leave(context),
        ),
      AgeBand.under13 => _AgeBlocked(
          deleteAccount: widget.deleteAccount,
          onLeave: () => widget.leave(context),
        ),
      AgeBand.under15 => widget.builder(false),
      AgeBand.ok || null => widget.builder(true),
    };
  }
}

/// Onglet Chat pour les moins de 15 ans.
class NaxciLocked extends StatelessWidget {
  const NaxciLocked({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline_rounded, color: t.textTertiary, size: 40),
            const SizedBox(height: 12),
            Text(tr('age.naxci_locked'),
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                    color: t.textSecondary, fontSize: 15, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

/// Fond commun aux deux écrans d'âge : contenu centré et défilant.
class _AgePage extends StatelessWidget {
  final List<Widget> children;

  const _AgePage({required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.surfaceBase,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LinguaSpacing.screen),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _title(BuildContext context, String text) => Semantics(
      header: true,
      child: Text(text,
          textAlign: TextAlign.center,
          style: GoogleFonts.oswald(
              color: context.tokens.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700)),
    );

Widget _body(BuildContext context, String text) => Text(text,
    textAlign: TextAlign.center,
    style: GoogleFonts.manrope(
        color: context.tokens.textSecondary, fontSize: 14, height: 1.5));

Widget _error(BuildContext context, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
              color: context.tokens.danger, fontSize: 13)),
    );

Future<bool> _confirm(
  BuildContext context, {
  required String body,
  required String action,
}) async {
  final t = context.tokens;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: t.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
      content: Text(body,
          style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tr('common.cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Question neutre : rien n'est présélectionné et aucun seuil n'est annoncé.
class _AgeQuestion extends StatefulWidget {
  final Future<AgeBand?> Function(int year, int month) save;
  final ValueChanged<AgeBand> onSaved;
  final VoidCallback onLeave;

  const _AgeQuestion({
    required this.save,
    required this.onSaved,
    required this.onLeave,
  });

  @override
  State<_AgeQuestion> createState() => _AgeQuestionState();
}

class _AgeQuestionState extends State<_AgeQuestion> {
  int? _month;
  int? _year;
  bool _saving = false;
  bool _failed = false;

  Future<void> _submit() async {
    final month = _month!;
    final year = _year!;
    final confirmed = await _confirm(
      context,
      body: tr('age.confirm', {'m': '$month', 'y': '$year'}),
      action: tr('common.continue'),
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final band = await widget.save(year, month);
    if (!mounted) return;
    if (band == null || band == AgeBand.unknown) {
      setState(() {
        _saving = false;
        _failed = true;
      });
    } else {
      widget.onSaved(band);
    }
  }

  Widget _picker({
    required String label,
    required int? value,
    required Iterable<int> values,
    required ValueChanged<int?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      isEmpty: value == null,
      child: DropdownButtonHideUnderline(
        // Sans ce nom, le lecteur d'écran annonce un bouton muet.
        child: MergeSemantics(
          child: Semantics(
            label: label,
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              isDense: false,
              onChanged: _saving ? null : onChanged,
              items: [
                for (final v in values)
                  DropdownMenuItem(value: v, child: Text('$v')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().year;
    return _AgePage(
      children: [
        _title(context, tr('age.title')),
        const SizedBox(height: 12),
        _body(context, tr('age.why')),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _picker(
                label: tr('age.month'),
                value: _month,
                values: [for (var m = 1; m <= 12; m++) m],
                onChanged: (v) => setState(() => _month = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _picker(
                label: tr('age.year'),
                value: _year,
                values: [for (var y = now; y >= now - 100; y--) y],
                onChanged: (v) => setState(() => _year = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_failed) _error(context, tr('age.error')),
        CopilotButton(
          label: tr('common.continue'),
          onPressed:
              _saving || _month == null || _year == null ? null : _submit,
          loading: _saving,
          expand: true,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _saving ? null : widget.onLeave,
          child: Text(tr('profile.logout')),
        ),
      ],
    );
  }
}

/// Moins de 13 ans : accès fermé, suppression du compte proposée.
class _AgeBlocked extends StatefulWidget {
  final Future<bool> Function() deleteAccount;
  final VoidCallback onLeave;

  const _AgeBlocked({required this.deleteAccount, required this.onLeave});

  @override
  State<_AgeBlocked> createState() => _AgeBlockedState();
}

class _AgeBlockedState extends State<_AgeBlocked> {
  bool _deleting = false;
  bool _failed = false;

  Future<void> _delete() async {
    final confirmed = await _confirm(
      context,
      body: tr('age.delete_confirm'),
      action: tr('common.delete'),
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _deleting = true;
      _failed = false;
    });
    final ok = await widget.deleteAccount();
    if (!mounted) return;
    setState(() {
      _deleting = false;
      _failed = !ok;
    });
    if (ok) widget.onLeave();
  }

  @override
  Widget build(BuildContext context) {
    return _AgePage(
      children: [
        _title(context, tr('age.blocked_title')),
        const SizedBox(height: 12),
        _body(context, tr('age.blocked')),
        const SizedBox(height: 24),
        if (_failed) _error(context, tr('age.delete_failed')),
        CopilotButton(
          label: tr('age.delete'),
          onPressed: _deleting ? null : _delete,
          loading: _deleting,
          expand: true,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _deleting ? null : widget.onLeave,
          child: Text(tr('profile.logout')),
        ),
      ],
    );
  }
}
