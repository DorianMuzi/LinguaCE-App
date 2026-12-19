import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design/lingua_scale.dart';
import '../design/lingua_tokens.dart';
import '../i18n/app_strings.dart';
import '../services/account_service.dart';

/// Entrée « Supprimer mon compte » du Profil : confirmation explicite (case à
/// cocher), puis suppression. [onDeleted] n'est appelé qu'en cas de succès.
class DeleteAccountButton extends StatelessWidget {
  final Future<bool> Function() delete;
  final VoidCallback onDeleted;

  const DeleteAccountButton({
    super.key,
    required this.onDeleted,
    this.delete = AccountService.deleteAccount,
  });

  Future<void> _open(BuildContext context) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(delete: delete),
    );
    if (deleted == true) onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return TextButton(
      onPressed: () => _open(context),
      child: Text(tr('account.delete'),
          style: GoogleFonts.manrope(
              color: t.danger,
              fontSize: 14,
              decoration: TextDecoration.underline,
              decorationColor: t.danger)),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final Future<bool> Function() delete;

  const _DeleteAccountDialog({required this.delete});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _understood = false;
  bool _deleting = false;
  bool _failed = false;

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _failed = false;
    });
    final ok = await widget.delete();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _deleting = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Pendant la suppression, ni retour arrière ni annulation.
    return PopScope(
      canPop: !_deleting,
      child: AlertDialog(
        scrollable: true,
        backgroundColor: t.surfaceRaised,
        shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
        title: Text(tr('account.delete_q'),
            style: GoogleFonts.oswald(color: t.textPrimary, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('account.delete_desc'),
                style: GoogleFonts.manrope(
                    color: t.textSecondary, fontSize: 14, height: 1.5)),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _understood,
              onChanged: _deleting
                  ? null
                  : (v) => setState(() => _understood = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(tr('account.delete_ack'),
                  style: GoogleFonts.manrope(
                      color: t.textPrimary, fontSize: 14)),
            ),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: Text(tr('account.delete_failed'),
                    style: GoogleFonts.manrope(color: t.danger, fontSize: 13)),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed:
                _deleting ? null : () => Navigator.pop(context, false),
            child: Text(tr('common.cancel'),
                style: GoogleFonts.manrope(color: t.textSecondary)),
          ),
          TextButton(
            onPressed: _understood && !_deleting ? _delete : null,
            style: TextButton.styleFrom(foregroundColor: t.danger),
            child: _deleting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: t.danger,
                        semanticsLabel: tr('account.delete')),
                  )
                : Text(tr('common.delete'),
                    style: GoogleFonts.manrope(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
