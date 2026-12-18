import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../design/lingua_components.dart';
import '../design/lingua_scale.dart';
import '../design/lingua_tokens.dart';
import '../i18n/app_strings.dart';
import '../i18n/locale_controller.dart';
import '../models/models.dart';
import '../services/report_service.dart';

/// Ouvre la feuille « Signaler une erreur » pour un exercice donné.
///
/// Affiche un message de remerciement (ou d'échec) une fois la feuille
/// refermée. [submit] est injectable pour les tests.
Future<void> showReportSheet(
  BuildContext context, {
  required String lessonId,
  required int position,
  required Exercise exercise,
  Future<bool> Function(ReportCategory category, String comment)? submit,
}) {
  final send = submit ??
      (ReportCategory category, String comment) => ReportService.submit(
            lessonId: lessonId,
            position: position,
            exercise: exercise,
            category: category,
            comment: comment,
          );
  return _open(
    context,
    thanksKey: 'report.thanks',
    sheet: ReportSheet<ReportCategory>(
      categories: const [
        (ReportCategory.translit, 'report.cat_translit'),
        (ReportCategory.translation, 'report.cat_translation'),
        (ReportCategory.other, 'report.cat_other'),
      ],
      preview: _ExercisePreview(exercise),
      submit: send,
    ),
  );
}

/// Même feuille pour une réponse de Naxçi : on montre ce qui sera envoyé (la
/// question et la réponse) avant l'envoi.
Future<void> showChatReportSheet(
  BuildContext context, {
  required String question,
  required String reply,
  Future<bool> Function(ChatReportCategory category, String comment)? submit,
}) {
  final send = submit ??
      (ChatReportCategory category, String comment) => ReportService.submitChat(
            question: question,
            reply: reply,
            category: category,
            comment: comment,
          );
  return _open(
    context,
    thanksKey: 'report.chat_thanks',
    sheet: ReportSheet<ChatReportCategory>(
      categories: const [
        (ChatReportCategory.inappropriate, 'report.cat_inappropriate'),
        (ChatReportCategory.wrong, 'report.cat_wrong'),
        (ChatReportCategory.other, 'report.cat_other'),
      ],
      preview: _ChatPreview(question: question, reply: reply),
      submit: send,
    ),
  );
}

Future<void> _open(
  BuildContext context, {
  required Widget sheet,
  required String thanksKey,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.tokens.surfaceRaised,
    builder: (_) => sheet,
  );
  if (sent == true) {
    messenger.showSnackBar(SnackBar(content: Text(tr(thanksKey))));
  }
}

class ReportSheet<C> extends StatefulWidget {
  /// Motifs proposés (valeur, clé i18n). Le premier est présélectionné.
  final List<(C, String)> categories;

  /// Rappel de ce qui est signalé.
  final Widget preview;
  final Future<bool> Function(C category, String comment) submit;

  const ReportSheet({
    super.key,
    required this.categories,
    required this.preview,
    required this.submit,
  });

  @override
  State<ReportSheet<C>> createState() => _ReportSheetState<C>();
}

class _ReportSheetState<C> extends State<ReportSheet<C>> {
  late C _category = widget.categories.first.$1;
  final _comment = TextEditingController();
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _failed = false;
    });
    final ok = await widget.submit(_category, _comment.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _sending = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Padding(
      // Remonte au-dessus du clavier quand le champ de commentaire a le focus.
      padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              LinguaSpacing.screen, 0, LinguaSpacing.screen, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(tr('report.title'),
                    style: GoogleFonts.oswald(
                        color: t.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              CopilotCard(child: widget.preview),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (category, key) in widget.categories)
                    ChoiceChip(
                      label: Text(tr(key)),
                      selected: _category == category,
                      onSelected: _sending
                          ? null
                          : (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _comment,
                enabled: !_sending,
                maxLines: 3,
                minLines: 2,
                maxLength: ReportService.maxComment,
                decoration: InputDecoration(hintText: tr('report.comment_hint')),
              ),
              if (_failed) ...[
                const SizedBox(height: 4),
                Text(tr('report.failed'),
                    style: GoogleFonts.manrope(color: t.danger, fontSize: 13)),
              ],
              const SizedBox(height: 12),
              CopilotButton(
                label: tr('report.send'),
                onPressed: _sending ? null : _send,
                loading: _sending,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exercice signalé : latin d'abord, cyrillique et français en appui.
class _ExercisePreview extends StatelessWidget {
  final Exercise exercise;

  const _ExercisePreview(this.exercise);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(exercise.translit,
            style: GoogleFonts.manrope(
                color: t.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(exercise.cyrillic,
            style: GoogleFonts.manrope(color: t.goldInk, fontSize: 14)),
        const SizedBox(height: 2),
        Text(exercise.meaningFor(localeController.value),
            style:
                GoogleFonts.manrope(color: t.textSecondary, fontSize: 14)),
      ],
    );
  }
}

/// Question et réponse signalées, raccourcies à l'écran.
class _ChatPreview extends StatelessWidget {
  final String question;
  final String reply;

  const _ChatPreview({required this.question, required this.reply});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                GoogleFonts.manrope(color: t.textSecondary, fontSize: 13)),
        const SizedBox(height: 6),
        Text(reply,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 14)),
      ],
    );
  }
}
