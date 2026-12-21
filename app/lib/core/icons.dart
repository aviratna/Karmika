import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'icon_data.dart';

export 'icon_data.dart' show KmIcon;

/// A line icon from the designs, drawn in [color].
class Ico extends StatelessWidget {
  const Ico(this.icon, {super.key, this.size = 24, this.color, this.filled = false});

  final KmIcon icon;
  final double size;
  final Color? color;

  /// Fill the shape too (e.g. the rating star).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? Colors.black;
    return SvgPicture.string(
      filled
          ? kIconSvg[icon]!.replaceFirst('fill="none"', 'fill="currentColor"')
          : kIconSvg[icon]!,
      width: size,
      height: size,
      theme: SvgTheme(currentColor: c),
    );
  }
}

/// Work types store an icon name (admin-editable). Unknown names fall back.
KmIcon iconByName(String name) =>
    KmIcon.values.firstWhere((i) => i.name == name, orElse: () => KmIcon.briefcase);
