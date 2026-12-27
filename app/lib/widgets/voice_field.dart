import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../core/voice.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

/// A big text box with a microphone button: tap the microphone, speak in
/// the app's language, and the words are typed in ("speak to type").
/// Listening stops by itself when the person stops talking.
class VoiceTextField extends StatefulWidget {
  const VoiceTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.kind = VoiceKind.text,
    this.maxLength,
    this.maxLines = 1,
    this.fontSize = 22,
    this.onChanged,
    this.autofocus = false,
    this.prefix,
    this.showMic = true,
  });

  final TextEditingController controller;
  final String hint;
  final VoiceKind kind;
  final int? maxLength;
  final int maxLines;
  final double fontSize;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final Widget? prefix;

  /// false: no microphone of its own (a big Speak button above starts it).
  final bool showMic;

  @override
  State<VoiceTextField> createState() => VoiceTextFieldState();
}

enum _Mic { idle, listening, thinking }

/// Public so a big "Speak" button elsewhere on the screen can start the
/// microphone of this box ([toggle]).
class VoiceTextFieldState extends State<VoiceTextField> {
  bool get listening => _mic != _Mic.idle;

  _Mic _mic = _Mic.idle;
  String _before = '';

  void _say(String main, String sub) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(topSnack(context,
        content: TwoLine(main, sub,
            style: km(18, weight: w8, color: Colors.white), subStyle: km(14, color: Colors.white70)),
      ));
  }

  /// First use: say plainly where the voice goes, and ask.
  Future<bool> _askOnce() async {
    final st = context.read<AppState>();
    if (st.voiceAgreed) return true;
    final t = L.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KmColors.card,
        title: TwoLine(t.voiceConsentTitle, t.voiceConsentTitleSub,
            style: km(22, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
        content: TwoLine(t.voiceConsentBody, t.voiceConsentBodySub,
            style: km(18, height: 1.35), subStyle: km(14, color: KmColors.textSecondary, height: 1.3)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.voiceConsentNo, style: km(17, weight: w8, color: KmColors.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KmColors.green, minimumSize: const Size(64, 48)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.voiceConsentYes, style: km(18, weight: w8, color: Colors.white)),
          ),
        ],
      ),
    );
    if (yes == true) await st.agreeToVoice();
    return yes == true;
  }

  /// Starts listening, or stops it when already listening.
  Future<void> toggle() async {
    final st = context.read<AppState>();
    if (_mic == _Mic.listening) {
      await st.voice.stop();
      return;
    }
    if (_mic == _Mic.thinking) return;
    if (!await _askOnce() || !mounted) return;
    final t = L.of(context);
    _before = widget.controller.text.trim();
    setState(() => _mic = _Mic.listening);
    final ok = await st.voice.start(
      lang: st.lang,
      kind: widget.kind,
      onThinking: () {
        if (mounted) setState(() => _mic = _Mic.thinking);
      },
      onWords: (words, done) {
        if (!mounted) return;
        var text = [_before, words.trim()].where((x) => x.isNotEmpty).join(' ');
        final max = widget.maxLength;
        if (max != null && text.length > max) text = text.substring(0, max);
        widget.controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        widget.onChanged?.call(text);
        if (done) setState(() => _mic = _Mic.idle);
      },
      onProblem: (p) {
        if (!mounted) return;
        setState(() => _mic = _Mic.idle);
        switch (p) {
          case VoiceProblem.limit:
            _say(t.voiceLimit, t.voiceLimitSub);
          case VoiceProblem.noSpeech:
            _say(t.voiceNoSpeech, t.voiceNoSpeechSub);
          case VoiceProblem.network:
            _say(t.voiceNetwork, t.voiceNetworkSub);
          case VoiceProblem.unavailable:
            _say(t.voiceUnavailable, t.voiceUnavailableSub);
        }
      },
    );
    if (!ok && mounted) {
      setState(() => _mic = _Mic.idle);
      _say(t.voiceUnavailable, t.voiceUnavailableSub);
    }
  }

  @override
  void dispose() {
    if (_mic == _Mic.listening) context.read<AppState>().voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final on = _mic != _Mic.idle;
    OutlineInputBorder border(Color c, double w) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c, width: w));
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: TextField(
          controller: widget.controller,
          autofocus: widget.autofocus,
          maxLength: widget.maxLength,
          maxLines: widget.maxLines,
          minLines: 1,
          onChanged: widget.onChanged,
          readOnly: on,
          textCapitalization: TextCapitalization.sentences,
          style: km(widget.fontSize, weight: w8),
          decoration: InputDecoration(
            hintText: switch (_mic) {
              _Mic.idle => widget.hint,
              _Mic.listening => t.listening,
              _Mic.thinking => t.voiceThinking,
            },
            hintStyle: km(16, color: on ? KmColors.green : KmColors.textSecondary),
            prefixIcon: widget.prefix,
            counterText: '',
            filled: true,
            fillColor: KmColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: border(on ? KmColors.green : KmColors.border, on ? 3 : 2),
            focusedBorder: border(KmColors.green, 3),
          ),
        ),
      ),
      if (widget.showMic) ...[
      const SizedBox(width: 8),
      Semantics(
        button: true,
        label: _mic == _Mic.listening ? t.micStop : t.micSpeak,
        child: SizedBox(
          width: 60,
          child: KmBox(
            height: 60,
            radius: 18,
            color: on ? KmColors.green : KmColors.greenLight,
            onTap: toggle,
            child: Center(
              child: _mic == _Mic.thinking
                  ? const SizedBox(
                      width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                  : Ico(_mic == _Mic.listening ? KmIcon.stop : KmIcon.mic,
                      size: 30, color: on ? Colors.white : KmColors.green),
            ),
          ),
        ),
      ),
      ],
    ]);
  }
}
