import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

/// A big text box with a microphone button: tap the microphone, speak in
/// the app's language, and the words are typed in ("speak to type").
class VoiceTextField extends StatefulWidget {
  const VoiceTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.fontSize = 22,
    this.onChanged,
    this.autofocus = false,
    this.prefix,
  });

  final TextEditingController controller;
  final String hint;
  final int? maxLength;
  final int maxLines;
  final double fontSize;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final Widget? prefix;

  @override
  State<VoiceTextField> createState() => _VoiceTextFieldState();
}

class _VoiceTextFieldState extends State<VoiceTextField> {
  bool _listening = false;
  String _before = '';

  Future<void> _toggle() async {
    final st = context.read<AppState>();
    if (_listening) {
      await st.voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final t = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    _before = widget.controller.text.trim();
    setState(() => _listening = true);
    final ok = await st.voice.start(
      lang: st.lang,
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
        if (done) setState(() => _listening = false);
      },
    );
    if (!ok && mounted) {
      setState(() => _listening = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          backgroundColor: KmColors.black,
          content: TwoLine(t.voiceUnavailable, t.voiceUnavailableSub,
              style: km(18, weight: w8, color: Colors.white), subStyle: km(14, color: Colors.white70)),
        ));
    }
  }

  @override
  void dispose() {
    if (_listening) context.read<AppState>().voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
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
          textCapitalization: TextCapitalization.sentences,
          style: km(widget.fontSize, weight: w8),
          decoration: InputDecoration(
            hintText: _listening ? t.listening : widget.hint,
            hintStyle: km(16, color: _listening ? KmColors.green : KmColors.textSecondary),
            prefixIcon: widget.prefix,
            counterText: '',
            filled: true,
            fillColor: KmColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: border(_listening ? KmColors.green : KmColors.border, _listening ? 3 : 2),
            focusedBorder: border(KmColors.green, 3),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Semantics(
        button: true,
        label: _listening ? t.micStop : t.micSpeak,
        child: SizedBox(
          width: 60,
          child: KmBox(
          height: 60,
          radius: 18,
          color: _listening ? KmColors.green : KmColors.greenLight,
          onTap: _toggle,
          child: Center(
            child: Ico(_listening ? KmIcon.stop : KmIcon.mic,
                size: 30, color: _listening ? Colors.white : KmColors.green),
          ),
        ),
        ),
      ),
    ]);
  }
}
