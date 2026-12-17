import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design/lingua_scale.dart';
import '../design/lingua_tokens.dart';
import '../i18n/app_strings.dart';
import '../i18n/script_controller.dart';

/// Boîte de choix de l'écriture du tchétchène (latin / cyrillique), partagée
/// par le drawer et le profil. [context] doit rester monté pendant l'appel.
///
/// Les deux choix montrent le même mot, « Salam » / « Салам » : l'exemple
/// parle plus qu'un nom d'écriture traduit.
Future<void> showScriptPicker(BuildContext context) async {
  final t = context.tokens;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final picked = await showDialog<ChechenScript>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: t.surfaceRaised,
      shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
      title: Text(tr('set.script'),
          style: GoogleFonts.oswald(color: t.textPrimary, fontSize: 18)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('script.desc'),
              style: GoogleFonts.manrope(color: t.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          for (final s in ChechenScript.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                  '${tr('script.${s.key}')} — ${scriptExample(s)}',
                  style: GoogleFonts.manrope(
                      color: scriptController.value == s
                          ? t.accent
                          : t.textPrimary,
                      fontSize: 14,
                      fontWeight: scriptController.value == s
                          ? FontWeight.w600
                          : FontWeight.normal)),
              trailing: scriptController.value == s
                  ? Icon(Icons.check_rounded, color: t.accent, size: 18)
                  : null,
              selected: scriptController.value == s,
              onTap: () => Navigator.of(dialogContext).pop(s),
            ),
        ],
      ),
    ),
  );
  if (picked == null || picked == scriptController.value) return;
  await scriptController.setScript(picked);
  messenger?.showSnackBar(SnackBar(
    content: Text(tr('script.selected', {'script': tr('script.${picked.key}')}),
        style: GoogleFonts.manrope(color: Colors.white)),
    backgroundColor: t.accentStrong,
    behavior: SnackBarBehavior.floating,
    shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rMd),
    margin: const EdgeInsets.all(16),
  ));
}

/// Le mot « salut » dans l'écriture [s] (mot validé, voir `mock_data.dart`).
String scriptExample(ChechenScript s) =>
    s == ChechenScript.latin ? 'Salam' : 'Салам';
