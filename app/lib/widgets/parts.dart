import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';

/// Two (or more) tabs on a light grey track; the chosen one is white.
class SegTabs extends StatelessWidget {
  const SegTabs({super.key, required this.labels, required this.index, required this.onChanged, this.height = 48});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: KmColors.neutral, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              child: KmBox(
                height: height,
                radius: 13,
                color: i == index ? KmColors.card : Colors.transparent,
                onTap: () => onChanged(i),
                selected: i == index,
                semanticLabel: labels[i],
                child: Center(
                  child: Text(labels[i],
                      style: km(18, weight: w8, color: i == index ? KmColors.text : KmColors.textSecondary)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// A tile with a main word and a small second line. Selected = filled.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.main,
    this.sub = '',
    required this.selected,
    required this.onTap,
    this.color = KmColors.black,
    this.height = 74,
    this.fontSize = 20,
    this.tick = false,
  });
  final String main;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  /// A ✓ / empty box in front, for a yes/no choice.
  final bool tick;
  final Color color;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      child: KmBox(
        height: height,
        radius: 18,
        color: selected ? color : KmColors.card,
        borderColor: selected ? color : KmColors.border,
        borderWidth: selected ? 3 : 2,
        onTap: onTap,
        selected: selected,
        semanticLabel: main,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (tick) ...[
                Ico(selected ? KmIcon.checkCircle : KmIcon.circle,
                    size: 28, color: selected ? Colors.white : KmColors.textSecondary),
                const SizedBox(width: 10),
              ],
              TwoLine(main, sub,
                  align: tick ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  style: km(fontSize, weight: w8, height: 1.15, color: selected ? Colors.white : KmColors.text),
                  subStyle: km(13, weight: w6, color: selected ? Colors.white70 : KmColors.textSecondary)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Lays children out two per row.
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.children, this.gap = 12});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(Row(children: [
        Expanded(child: children[i]),
        SizedBox(width: gap),
        Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
      ]));
    }
    return Column(children: rows);
  }
}

/// Coloured note with an icon, a bold line and a small line.
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.icon,
    required this.main,
    this.sub = '',
    this.bg = KmColors.greenLight,
    this.fg = KmColors.greenText,
    this.iconColor,
    this.border,
  });
  final KmIcon icon;
  final String main;
  final String sub;
  final Color bg;
  final Color fg;
  final Color? iconColor;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: border == null ? null : Border.all(color: border!, width: 2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Ico(icon, size: 24, color: iconColor ?? fg),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TwoLine(main, sub,
              style: km(16, weight: w8, color: fg, height: 1.3),
              subStyle: km(15, color: fg, height: 1.3)),
        ),
      ]),
    );
  }
}

/// Small coloured label, e.g. "कोड", "तपासणी सुरू".
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, required this.fg, required this.bg});
  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: km(14, weight: w8, color: fg)),
      );
}

/// Round initial / number badge for a person.
class InitialCircle extends StatelessWidget {
  const InitialCircle(this.text, {super.key, this.size = 52, this.bg = KmColors.greenLight, this.fg = KmColors.greenText});
  final String text;
  final double size;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(text, style: km(size * 0.4, weight: w8, color: fg)),
      );
}

/// Big number pad: 1–9, delete, 0, and an optional extra key.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.onDigit, required this.onDelete, this.keyHeight = 64, this.extra});
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final double keyHeight;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    Widget key(String d) => KmBox(
          height: keyHeight,
          radius: 16,
          borderColor: KmColors.border,
          onTap: () => onDigit(d),
          semanticLabel: d,
          child: Center(child: Text(d, style: km(30, weight: w8))),
        );
    Widget row(List<Widget> keys) => Row(children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: keys[i]),
          ]
        ]);
    return Column(children: [
      row([key('1'), key('2'), key('3')]),
      const SizedBox(height: 10),
      row([key('4'), key('5'), key('6')]),
      const SizedBox(height: 10),
      row([key('7'), key('8'), key('9')]),
      const SizedBox(height: 10),
      row([
        KmBox(
          height: keyHeight,
          radius: 16,
          color: KmColors.neutral,
          onTap: onDelete,
          semanticLabel: t.deleteKey,
          child: const Center(child: Ico(KmIcon.backspace, size: 30, color: KmColors.text)),
        ),
        key('0'),
        extra ?? const SizedBox(),
      ]),
    ]);
  }
}

/// Boxes that show typed digits one per box (code entry).
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({super.key, required this.length, required this.value, this.error = false, this.height = 72});
  final int length;
  final String value;
  final bool error;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 0; i < length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: KmColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: error
                    ? KmColors.red
                    : i == value.length
                        ? KmColors.green
                        : KmColors.border,
                width: error || i == value.length ? 3 : 2,
              ),
            ),
            child: Text(i < value.length ? value[i] : '', style: km(height * 0.55, weight: w8)),
          ),
        ),
      ]
    ]);
  }
}

/// "Speak (optional)" button. Real recording and upload arrive with the
/// backend step; for now it only shows the recorded state.
class VoiceButton extends StatelessWidget {
  const VoiceButton({
    super.key,
    required this.recorded,
    required this.onTap,
    required this.label,
    this.sub = '',
    required this.recordedLabel,
    this.recordedSub = '',
    this.height = 56,
  });
  final bool recorded;
  final VoidCallback onTap;
  final String label;
  final String sub;
  final String recordedLabel;
  final String recordedSub;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = recorded ? KmColors.greenText : KmColors.green;
    return KmBox(
      height: height,
      radius: 18,
      color: recorded ? KmColors.greenLight : KmColors.card,
      borderColor: KmColors.green,
      borderWidth: recorded ? 2 : 3,
      onTap: onTap,
      semanticLabel: recorded ? recordedLabel : label,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Ico(KmIcon.mic, size: 28, color: fg),
        const SizedBox(width: 10),
        Flexible(
          child: TwoLine(recorded ? recordedLabel : label, recorded ? recordedSub : sub,
              style: km(19, weight: w8, color: fg, height: 1.15),
              subStyle: km(14, weight: w6, color: fg)),
        ),
      ]),
    );
  }
}

/// A plain white card with the standard border.
class KmCard extends StatelessWidget {
  const KmCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20});
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: KmColors.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: KmColors.border, width: 2),
        ),
        child: child,
      );
}

/// Underlined text link.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, required this.onTap, this.color = KmColors.green, this.size = 17});
  final String label;
  final VoidCallback onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(label,
                textAlign: TextAlign.center,
                style: km(size, weight: w8, color: color).copyWith(decoration: TextDecoration.underline, decorationColor: color)),
          ),
        ),
      );
}


/// Work groups in the order they are shown: (group id, heading, English line).
List<(String, String, String)> workGroups(L t) => [
      ('farm', t.grpFarm, t.grpFarmSub),
      ('driving', t.grpDriving, t.grpDrivingSub),
      ('building', t.grpBuilding, t.grpBuildingSub),
      ('home_shop', t.grpHomeShop, t.grpHomeShopSub),
      ('other', t.grpOther, t.grpOtherSub),
    ];

/// Asks a number with big − / + buttons (a contractor's group size, how
/// many of the group came, or a worker's asked rate in [step]s shown with
/// [show]). Null if the person goes back.
Future<int?> askCount(BuildContext context,
    {required String title,
    required String sub,
    required int min,
    required int max,
    required int start,
    int step = 1,
    String Function(int n)? show}) {
  final t = L.of(context);
  var n = start.clamp(min, max);
  Widget btn(String label, KmIcon icon, Color bg, Color fg, VoidCallback? onTap) => SizedBox(width: 72, child: KmBox(
        height: 72,
        radius: 18,
        color: onTap == null ? KmColors.neutral : bg,
        button: true,
        onTap: onTap,
        semanticLabel: label,
        child: Center(child: Ico(icon, size: 32, color: onTap == null ? KmColors.textSecondary : fg)),
      ));
  return showDialog<int>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        backgroundColor: KmColors.page,
        title: TwoLine(title, sub, style: km(22, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
        content: Row(children: [
          btn(t.fewer, KmIcon.minus, KmColors.card, KmColors.text,
              n > min ? () => set(() => n = (n - step).clamp(min, max)) : null),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(show?.call(n) ?? t.digits(n),
                    textAlign: TextAlign.center, style: km(56, weight: w8, height: 1)),
              ),
            ),
          ),
          btn(t.more, KmIcon.plus, KmColors.green, Colors.white,
              n < max ? () => set(() => n = (n + step).clamp(min, max)) : null),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(t.goBack, style: km(18, weight: w8)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: KmColors.green, minimumSize: const Size(120, 52)),
            onPressed: () => Navigator.pop(c, n),
            child: Text(t.okWord, style: km(18, weight: w8, color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}
