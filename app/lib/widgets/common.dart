import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_state.dart';
import '../core/icons.dart';
import '../core/speech.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

/// Page frame used by every screen: page colour, safe padding, header on top,
/// content in the middle and the big action buttons pinned to the bottom.
class KmScreen extends StatelessWidget {
  const KmScreen({
    super.key,
    this.header,
    required this.children,
    this.bottom = const [],
    this.scroll = true,
    this.gap = 16,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 20),
  });

  final Widget? header;
  final List<Widget> children;
  final List<Widget> bottom;
  final bool scroll;
  final double gap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _spaced(children, gap),
    );
    return Scaffold(
      backgroundColor: KmColors.page,
      body: SafeArea(
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[header!, SizedBox(height: gap)],
              Expanded(
                child: scroll
                    ? SingleChildScrollView(child: content)
                    : content,
              ),
              if (bottom.isNotEmpty) ...[
                const SizedBox(height: 12),
                ..._spaced(bottom, 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

List<Widget> _spaced(List<Widget> items, double gap) => [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) SizedBox(height: gap),
        items[i],
      ]
    ];

/// Header: round back button · title + one-line subtitle · speaker button.
class KmHeader extends StatelessWidget {
  const KmHeader({
    super.key,
    required this.title,
    this.sub = '',
    required this.speak,
    this.showBack = true,
    this.onBack,
    this.trailing,
    this.titleSize = 26,
  });

  final String title;
  final String sub;
  final String speak;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBack) ...[
          BackCircle(onTap: onBack),
          const SizedBox(width: 12),
        ],
        Expanded(
          // Read first, as one heading: the title, then its small line.
          child: Semantics(
            header: true,
            child: MergeSemantics(
              child: TwoLine(
                title,
                sub,
                style: km(titleSize, weight: w8, height: 1.2),
                subStyle: km(15, color: KmColors.textSecondary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        trailing ?? SpeakerButton(text: speak),
      ],
    );
  }
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    return Semantics(
      button: true,
      label: t.back,
      child: _Circle(
        size: 52,
        color: KmColors.card,
        border: const BorderSide(color: KmColors.border, width: 2),
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: const Ico(KmIcon.back, size: 26, color: KmColors.text),
      ),
    );
  }
}

/// Light orange speaker button that reads the screen aloud.
class SpeakerButton extends StatelessWidget {
  const SpeakerButton({super.key, required this.text, this.size = 52});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final lang = context.read<AppState>().lang;
    return Semantics(
      button: true,
      label: t.listen,
      child: _Circle(
        size: size,
        color: KmColors.orangeLight,
        onTap: () => Speech.instance.speak(text, lang),
        child: Ico(KmIcon.speaker, size: size * 0.52, color: KmColors.orangeText),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({
    required this.size,
    required this.color,
    required this.child,
    this.border = BorderSide.none,
    this.onTap,
  });
  final double size;
  final Color color;
  final BorderSide border;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: color,
        shape: CircleBorder(side: border),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Center(child: child)),
      ),
    );
  }
}

/// Main text with a small second line (usually English). The second line is
/// hidden when empty (e.g. when the app is already in English).
class TwoLine extends StatelessWidget {
  const TwoLine(
    this.main,
    this.sub, {
    super.key,
    required this.style,
    required this.subStyle,
    this.align = CrossAxisAlignment.start,
    this.gap = 0,
  });

  final String main;
  final String sub;
  final TextStyle style;
  final TextStyle subStyle;
  final CrossAxisAlignment align;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final textAlign = switch (align) {
      CrossAxisAlignment.center => TextAlign.center,
      CrossAxisAlignment.end => TextAlign.end,
      _ => TextAlign.start,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text(main, style: style, textAlign: textAlign),
        if (sub.isNotEmpty) ...[
          SizedBox(height: gap),
          Text(sub, style: subStyle, textAlign: textAlign),
        ],
      ],
    );
  }
}

/// A rounded tappable box. Used for big buttons, tiles and cards.
class KmBox extends StatelessWidget {
  const KmBox({
    super.key,
    required this.child,
    this.onTap,
    this.color = KmColors.card,
    this.borderColor,
    this.borderWidth = 2,
    this.radius = 20,
    this.height,
    this.minHeight,
    this.padding = EdgeInsets.zero,
    this.semanticLabel,
    this.button = false,
    this.selected,
  });

  /// A button even while [onTap] is null: read out as a disabled button.
  final bool button;

  /// For choice tiles: read out as selected / not selected.
  final bool? selected;

  final Widget child;

  /// Grows past this height when the content needs it.
  final double? minHeight;
  final VoidCallback? onTap;
  final Color color;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final double? height;
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!, width: borderWidth),
    );
    Widget box = Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      // No InkWell on a plain card: it would merge the card's buttons into
      // one screen-reader item (e.g. "Call driver" inside the driver card).
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
    if (height != null) box = SizedBox(height: height, child: box);
    if (minHeight != null) box = ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight!), child: box);
    final isButton = button || onTap != null;
    if (isButton || semanticLabel != null || selected != null) {
      // With a label, the label is what is read: the words inside are not
      // read a second time (number keys were read twice).
      box = Semantics(
        button: isButton,
        enabled: isButton ? onTap != null : null,
        selected: selected,
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: box,
      );
    }
    return box;
  }
}

/// Big full-width button with optional icon and an optional small line.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    this.sub = '',
    this.icon,
    required this.onTap,
    this.color = KmColors.green,
    this.textColor = Colors.white,
    this.borderColor,
    this.height = 84,
    this.fontSize = 30,
    this.subColor,
    this.subInline = false,
    this.busy = false,
  });

  final String label;
  final String sub;
  final KmIcon? icon;

  /// Shows a spinner in place of the icon (and the button cannot be pressed).
  final bool busy;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final Color? borderColor;
  final double height;
  final double fontSize;
  final Color? subColor;
  final bool subInline;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = enabled ? color : KmColors.disabled;
    final fg = enabled ? textColor : Colors.white;
    final subStyle = km(subInline ? 15 : 13, color: subColor ?? fg.withValues(alpha: 0.9), height: 1.1);
    final text = subInline
        ? Text.rich(
            TextSpan(children: [
              TextSpan(text: label, style: km(fontSize, weight: w8, color: fg, height: 1.1)),
              if (sub.isNotEmpty) TextSpan(text: '  $sub', style: subStyle),
            ]),
            textAlign: TextAlign.center,
          )
        : TwoLine(label, sub,
            style: km(fontSize, weight: w8, color: fg, height: 1.1),
            subStyle: subStyle,
            align: CrossAxisAlignment.center);
    return KmBox(
      height: height,
      radius: 22,
      color: bg,
      borderColor: enabled ? borderColor : null,
      borderWidth: 3,
      onTap: onTap,
      button: true,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy) ...[
            SizedBox(
                width: fontSize,
                height: fontSize,
                child: CircularProgressIndicator(strokeWidth: 3, color: fg)),
            const SizedBox(width: 12),
          ] else if (icon != null) ...[
            Ico(icon!, size: fontSize * 1.05, color: fg),
            const SizedBox(width: 12),
          ],
          Flexible(child: text),
        ],
      ),
    );
  }
}

/// Light green banner with a check-circle: "done" messages.
class SuccessBanner extends StatelessWidget {
  const SuccessBanner({
    super.key,
    required this.title,
    this.sub = '',
    this.onTap,
    this.height,
  });

  final String title;
  final String sub;
  final VoidCallback? onTap;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      // height is the smallest height: long Marathi text on a narrow phone
      // may need a third line, so the banner grows instead of cutting it.
      child: KmBox(
        color: KmColors.greenLight,
        borderColor: KmColors.green,
        minHeight: height,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Ico(KmIcon.checkCircle, size: 34, color: KmColors.green),
            const SizedBox(width: 12),
            Expanded(
              child: TwoLine(title, sub,
                  style: km(20, weight: w8, color: KmColors.greenText, height: 1.2),
                  subStyle: km(15, color: KmColors.greenText)),
            ),
            if (onTap != null)
              const Ico(KmIcon.chevronRight, size: 28, color: KmColors.greenText),
          ],
        ),
      ),
    );
  }
}

/// "१. काम  Work" style step label.
class StepLabel extends StatelessWidget {
  const StepLabel(this.main, this.sub, {super.key});
  final String main;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Text.rich(TextSpan(children: [
      TextSpan(text: main, style: km(18, weight: w8)),
      if (sub.isNotEmpty)
        TextSpan(text: '  $sub', style: km(15, color: KmColors.textSecondary)),
    ]));
  }
}

/// A short message shown at the top of the screen, so it never covers the
/// big buttons at the bottom (Send, Check in...).
SnackBar topSnack(BuildContext context,
    {required Widget content, Color backgroundColor = KmColors.black, Duration duration = const Duration(seconds: 4)}) {
  final h = MediaQuery.sizeOf(context).height;
  final top = MediaQuery.paddingOf(context).top;
  return SnackBar(
    content: content,
    backgroundColor: backgroundColor,
    duration: duration,
    behavior: SnackBarBehavior.floating,
    dismissDirection: DismissDirection.up,
    // A tap anywhere on it closes it, so it never stays over Back.
    action: SnackBarAction(label: '✕', textColor: Colors.white, onPressed: () {}),
    // Floating snack bars sit above their bottom margin: this margin puts
    // it just below the screen header (about 150 high), not over Back.
    margin: EdgeInsets.fromLTRB(12, 0, 12, (h - top - 240).clamp(0, h)),
  );
}

/// Short message for buttons whose screens come in a later phase.
void showComingSoon(BuildContext context) {
  final t = L.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(topSnack(context,
      content: TwoLine(t.comingSoon, t.comingSoonSub,
          style: km(18, weight: w8, color: Colors.white),
          subStyle: km(14, color: Colors.white70)),
    ));
}

Future<void> callPhone(String number) async {
  final uri = Uri(scheme: 'tel', path: number);
  await launchUrl(uri);
}

/// Round white button with a person icon that opens "My profile".
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: L.of(context).myProfile,
        child: _Circle(
          size: 52,
          color: KmColors.card,
          border: const BorderSide(color: KmColors.border, width: 2),
          onTap: onTap,
          child: const Ico(KmIcon.person, size: 26, color: KmColors.text),
        ),
      );
}
