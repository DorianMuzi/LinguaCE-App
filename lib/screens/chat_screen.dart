import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design/lingua_components.dart';
import '../design/lingua_tokens.dart';
import '../design/lingua_scale.dart';
import '../i18n/app_strings.dart';
import '../i18n/locale_controller.dart';
import '../i18n/script_controller.dart';
import '../models/models.dart';
import '../services/claude_service.dart';
import '../services/chat_service.dart';
import '../services/onboarding_service.dart';
import '../widgets/letter_bar.dart';
import '../widgets/report_sheet.dart';

/// Brouillon à déposer dans le champ de saisie du chat depuis un autre écran
/// (p. ex. « Pratiquer le mot du jour » sur l'accueil). Jamais envoyé
/// automatiquement : l'utilisateur relit, modifie, et garde la main sur son
/// quota quotidien.
final chatDraft = ValueNotifier<String?>(null);

/// Question à laquelle répond la réponse de Naxçi en position [index], ou
/// `null` si cette bulle ne se signale pas : message de l'utilisateur, accueil
/// (aucune question avant) ou message d'erreur local.
String? reportableQuestion(List<ChatMessage> messages, int index) {
  final msg = messages[index];
  if (msg.isUser || msg.text.startsWith('⚠️')) return null;
  for (var i = index - 1; i >= 0; i--) {
    if (messages[i].isUser) return messages[i].text;
  }
  return null;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _inputFocus = FocusNode();
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _loadingHistory = true;

  /// Réponse en cours de réception : on ne propose pas de la signaler avant la
  /// fin (le texte envoyé serait tronqué).
  bool _streaming = false;

  /// Langue des réponses de l'IA = langue d'interface (FR / EN / RU / CE).
  /// En CE, l'IA répond en tchétchène. L'écriture (latin ou cyrillique) est
  /// celle du réglage « Écriture du tchétchène » : le serveur la fournit.
  String get _aiLang => localeController.value;

  @override
  void initState() {
    super.initState();
    chatDraft.addListener(_consumeDraft);
    _consumeDraft(); // brouillon déposé avant la (re)création de l'écran
    _loadHistory();
  }

  void _consumeDraft() {
    final draft = chatDraft.value;
    if (draft == null) return;
    chatDraft.value = null;
    _controller.value = TextEditingValue(
      text: draft,
      selection: TextSelection.collapsed(offset: draft.length),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _inputFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    chatDraft.removeListener(_consumeDraft);
    _controller.dispose();
    _inputFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final saved = await ChatService.loadMessages();
    if (!mounted) return;
    setState(() {
      _messages = saved.isEmpty ? _welcomeMessages() : saved;
      _loadingHistory = false;
    });
    _scrollToBottom();
  }

  /// Message d'accueil dans la langue d'interface (clé i18n chat.welcome).
  List<ChatMessage> _welcomeMessages() => [
        ChatMessage(
          text: tr('chat.welcome'),
          isUser: false,
          timestamp: DateTime.now(),
        ),
      ];

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isTyping) return;

    final userMsg =
        ChatMessage(text: text, isUser: true, timestamp: DateTime.now());

    setState(() {
      _messages.add(userMsg);
      _controller.clear();
    });
    ChatService.saveMessage(userMsg);
    await _requestReply();
  }

  /// Demande une réponse de Naxçi pour l'historique courant, en streaming :
  /// la bulle apparaît au premier fragment puis grandit au fil des tokens.
  Future<void> _requestReply() async {
    setState(() {
      _isTyping = true;
      _streaming = true;
    });
    _scrollToBottom();
    int? aiIndex;
    try {
      final reply = await ClaudeService.send(
        messages: List.unmodifiable(_messages),
        language: _aiLang,
        level: OnboardingService.level,
        script: effectiveScript,
        onDelta: (partial) {
          if (!mounted) return;
          setState(() {
            if (aiIndex == null) {
              _isTyping = false;
              _messages.add(ChatMessage(
                  text: partial, isUser: false, timestamp: DateTime.now()));
              aiIndex = _messages.length - 1;
            } else {
              // Même timestamp → même clé de widget : pas de re-création.
              _messages[aiIndex!] = ChatMessage(
                  text: partial,
                  isUser: false,
                  timestamp: _messages[aiIndex!].timestamp);
            }
          });
          _autoScroll();
        },
      );
      if (!mounted) return;

      final aiMsg =
          ChatMessage(text: reply, isUser: false, timestamp: DateTime.now());
      setState(() {
        if (aiIndex == null) {
          _messages.add(aiMsg);
        } else {
          _messages[aiIndex!] = aiMsg;
        }
        _isTyping = false;
        _streaming = false;
      });
      ChatService.saveMessage(aiMsg);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        // Retire une éventuelle bulle partielle avant d'afficher l'erreur.
        if (aiIndex != null) _messages.removeAt(aiIndex!);
        _messages.add(ChatMessage(
          text: '⚠️ Erreur : ${e.toString().replaceFirst('Exception: ', '')}',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isTyping = false;
        _streaming = false;
      });
    }
    _scrollToBottom();
  }

  void _report(ChatMessage msg, String question) =>
      showChatReportSheet(context, question: question, reply: msg.text);

  /// Suit le bas de la liste pendant le streaming (saut direct, léger).
  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _clearHistory() async {
    final t = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surfaceRaised,
        shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rLg),
        title: Text(tr('chat.clear_q'),
            style: GoogleFonts.oswald(
                color: t.textPrimary, fontSize: 17)),
        content: Text(tr('chat.clear_desc'),
            style: GoogleFonts.manrope(color: t.textSecondary, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('common.cancel'),
                style: GoogleFonts.manrope(color: t.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('common.delete'),
                style: GoogleFonts.manrope(
                    color: t.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ChatService.clearHistory();
    if (!mounted) return;
    setState(() => _messages = _welcomeMessages());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        _buildHeader(t),
        Expanded(
          child: _loadingHistory
              ? Center(child: CircularProgressIndicator(color: t.accent))
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (_isTyping && i == _messages.length) {
                      return _buildTypingIndicator(t);
                    }
                    final inProgress = _streaming && i == _messages.length - 1;
                    return _buildMessage(t, _messages[i],
                        question: inProgress
                            ? null
                            : reportableQuestion(_messages, i));
                  },
                ),
        ),
        // Démarrage à froid : suggestions tant qu'aucun message utilisateur.
        if (!_loadingHistory && !_isTyping && !_messages.any((m) => m.isUser))
          _buildSuggestions(t),
        _buildInputBar(t),
      ],
    );
  }

  Widget _buildSuggestions(LinguaTokens t) {
    final suggestions = [
      tr('chat.sugg_hello'),
      tr('chat.sugg_intro'),
      tr('chat.sugg_proverb'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in suggestions)
            ActionChip(
              label: Text(s,
                  style:
                      GoogleFonts.manrope(fontSize: 13, color: t.textPrimary)),
              backgroundColor: t.surfaceRaised,
              side: BorderSide(color: t.outline),
              shape: const RoundedRectangleBorder(
                  borderRadius: LinguaRadius.rPill),
              onPressed: () {
                _controller.text = s;
                _sendMessage();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(LinguaTokens t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: t.surfaceRaised,
        border: Border(bottom: BorderSide(color: t.outlineSubtle)),
      ),
      child: Row(
        children: [
          Icon(Icons.psychology_outlined, color: t.accent, size: 18),
          const SizedBox(width: 6),
          Text(tr('chat.ai_label'),
              style: GoogleFonts.jetBrainsMono(color: t.accent, fontSize: 12)),
          const Spacer(),
          IconButton(
            onPressed: _clearHistory,
            icon: Icon(Icons.delete_outline_rounded,
                color: t.textTertiary, size: 20),
            tooltip: tr('common.delete'),
            // Pas de `constraints` vide : il ramenait la cible à la taille de
            // l'icône (20 px). Le thème garantit ≥ 44 px.
          ),
        ],
      ),
    );
  }

  // ── Actions sur les messages (appui long / clic droit) ───────────────────
  void _showMessageActions(ChatMessage msg) {
    final t = context.tokens;
    showModalBottomSheet(
      context: context,
      backgroundColor: t.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: t.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading:
                  Icon(Icons.copy_rounded, color: t.textSecondary, size: 20),
              title: Text(tr('chat.copy'),
                  style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
              onTap: () {
                Navigator.pop(ctx);
                _copyMessage(msg);
              },
            ),
            if (msg.isUser)
              ListTile(
                leading:
                    Icon(Icons.edit_rounded, color: t.textSecondary, size: 20),
                title: Text(tr('chat.edit'),
                    style:
                        GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
                onTap: () {
                  Navigator.pop(ctx);
                  _editMessage(msg);
                },
              )
            // Sans question avant elle (accueil), rien à régénérer.
            else if (_messages.take(_messages.indexOf(msg)).any((m) => m.isUser))
              ListTile(
                leading: Icon(Icons.refresh_rounded,
                    color: t.textSecondary, size: 20),
                title: Text(tr('chat.regenerate'),
                    style:
                        GoogleFonts.manrope(color: t.textPrimary, fontSize: 15)),
                onTap: () {
                  Navigator.pop(ctx);
                  _regenerate(msg);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _copyMessage(ChatMessage msg) {
    Clipboard.setData(ClipboardData(text: msg.text));
    if (!mounted) return;
    final t = context.tokens;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(tr('chat.copied'), style: GoogleFonts.manrope(color: Colors.white)),
      backgroundColor: t.accentStrong,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 1),
      shape: const RoundedRectangleBorder(borderRadius: LinguaRadius.rMd),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _editMessage(ChatMessage msg) {
    // Pendant qu'une réponse arrive, la liste ne doit pas être raccourcie.
    if (_isTyping || _streaming) return;
    final idx = _messages.indexOf(msg);
    if (idx < 0) return;
    final removed = _messages.sublist(idx);
    setState(() {
      _messages = _messages.sublist(0, idx);
      _controller.text = msg.text;
      _controller.selection =
          TextSelection.collapsed(offset: msg.text.length);
    });
    ChatService.deleteFrom(removed);
    _inputFocus.requestFocus();
  }

  Future<void> _regenerate(ChatMessage aiMsg) async {
    if (_isTyping || _streaming) return;
    final idx = _messages.indexOf(aiMsg);
    if (idx < 0) return;
    final removed = _messages.sublist(idx); // cette réponse et la suite
    setState(() => _messages = _messages.sublist(0, idx));
    await ChatService.deleteFrom(removed);
    await _requestReply();
  }

  Widget _buildMessage(LinguaTokens t, ChatMessage msg, {String? question}) {
    final isUser = msg.isUser;
    return Padding(
      key: ValueKey(msg.timestamp.millisecondsSinceEpoch),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                const NaxciAvatar(),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: GestureDetector(
                  onLongPress: () => _showMessageActions(msg),
                  onSecondaryTap: () => _showMessageActions(msg),
                  child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? t.accent : t.surfaceRaised,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                    border: isUser ? null : Border.all(color: t.outlineSubtle),
                    boxShadow: isUser ? null : t.shadowSm,
                  ),
                  child: isUser
                      ? Text(
                          msg.text,
                          style: GoogleFonts.manrope(
                            color: t.onAccent,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        )
                      : MarkdownBody(
                          data: msg.text,
                          softLineBreak: true,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.manrope(
                                color: t.textPrimary,
                                fontSize: 14,
                                height: 1.4),
                            strong: GoogleFonts.manrope(
                                color: t.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                            em: GoogleFonts.manrope(
                                color: t.textPrimary,
                                fontSize: 14,
                                fontStyle: FontStyle.italic),
                            code: GoogleFonts.jetBrainsMono(
                                color: t.codeInk,
                                fontSize: 12,
                                backgroundColor: t.surfaceSunken),
                            codeblockDecoration: BoxDecoration(
                              color: t.surfaceSunken,
                              borderRadius: LinguaRadius.rSm,
                            ),
                            listBullet: GoogleFonts.manrope(
                                color: t.textPrimary, fontSize: 14),
                          ),
                        ),
                ),
                  ),
              ),
              if (isUser) const SizedBox(width: 8),
            ],
          ),
          // Signalement visible sous chaque réponse de Naxçi : un geste caché
          // (appui long) ne suffit pas pour un public de tout âge.
          if (question != null)
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: IconButton(
                onPressed: () => _report(msg, question),
                icon: Icon(Icons.flag_outlined,
                    size: 18, color: t.textTertiary),
                tooltip: tr('report.title'),
              ),
            ),
          // Message d'erreur réseau → bouton Réessayer plutôt que retaper.
          if (!isUser && msg.text.startsWith('⚠️'))
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: TextButton.icon(
                onPressed: () => _retryAfterError(msg),
                icon: Icon(Icons.refresh_rounded, size: 16, color: t.accent),
                label: Text(tr('common.retry'),
                    style: GoogleFonts.manrope(
                        color: t.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }

  /// Relance la dernière requête après une erreur réseau : retire le
  /// message d'erreur (jamais persisté) et renvoie l'historique tel quel.
  Future<void> _retryAfterError(ChatMessage errMsg) async {
    if (_isTyping) return;
    final idx = _messages.indexOf(errMsg);
    if (idx < 0) return;
    setState(() => _messages.removeAt(idx));
    await _requestReply();
  }

  Widget _buildTypingIndicator(LinguaTokens t) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const NaxciAvatar(),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: t.surfaceRaised,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.outlineSubtle),
              boxShadow: t.shadowSm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children:
                  List.generate(3, (i) => _TypingDot(delay: i * 200)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(LinguaTokens t) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
      decoration: BoxDecoration(
        color: t.surfaceRaised,
        border: Border(top: BorderSide(color: t.outlineSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lettres tchétchènes, visibles pendant la saisie seulement.
          ListenableBuilder(
            listenable: _inputFocus,
            builder: (_, __) => _inputFocus.hasFocus
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LetterBar(
                        controller: _controller, focusNode: _inputFocus),
                  )
                : const SizedBox.shrink(),
          ),
          _buildInputRow(t),
        ],
      ),
    );
  }

  Widget _buildInputRow(LinguaTokens t) {
    return Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _inputFocus,
              style: GoogleFonts.manrope(color: t.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: tr('chat.hint'),
                hintStyle:
                    GoogleFonts.manrope(color: t.textTertiary, fontSize: 14),
                filled: true,
                fillColor: t.surfaceSunken,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: t.outline, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: t.outline, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: t.accent, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 12),
              ),
              onSubmitted: (_) => _sendMessage(),
              textInputAction: TextInputAction.send,
              maxLines: null,
              keyboardType: TextInputType.multiline,
            ),
          ),
          const SizedBox(width: 10),
          // Vrai bouton : libellé lu par les lecteurs d'écran, focus clavier,
          // retour visuel, cible de 48 px.
          IconButton.filled(
            onPressed: _sendMessage,
            tooltip: tr('chat.send'),
            icon: const Icon(Icons.send_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: t.accent,
              foregroundColor: t.onAccent,
              fixedSize: const Size.square(48),
            ),
          ),
        ],
    );
  }
}

class _TypingDot extends StatefulWidget {
  final int delay;
  const _TypingDot({required this.delay});

  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _anim.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: FadeTransition(
        opacity: _fade,
        child: CircleAvatar(radius: 4, backgroundColor: t.accent),
      ),
    );
  }
}
