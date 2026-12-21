import 'package:material_ui/material_ui.dart';

/// Colours from BUILD_GUIDE.md section 2.1. The meaning of each colour is fixed:
/// green = yes / workers, orange = farmers / money, purple = vehicles,
/// teal = permanent jobs, red = cancel / danger only.
abstract final class KmColors {
  static const green = Color(0xFF1E6B3A);
  static const greenText = Color(0xFF14502A);
  static const greenLight = Color(0xFFE3F1E7);
  static const orange = Color(0xFFB45309);
  static const orangeText = Color(0xFF9A4A07);
  static const orangeLight = Color(0xFFFDEBD3);
  static const orangeNote = Color(0xFFFFF6E8);
  static const purple = Color(0xFF6D28D9);
  static const purpleDark = Color(0xFF5B21B6);
  static const purpleLight = Color(0xFFEDE7FB);
  static const teal = Color(0xFF0F766E);
  static const tealLight = Color(0xFFE1F3F0);
  static const red = Color(0xFFB42318);
  static const redLight = Color(0xFFFDECEA);
  static const blue = Color(0xFF1D4ED8);
  static const page = Color(0xFFFAF7F0);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5DFD0);
  static const text = Color(0xFF1C1C1C);
  static const textSecondary = Color(0xFF4A4A4A);
  static const disabled = Color(0xFF6B6B6B);
  static const neutral = Color(0xFFECE7DC);
  static const black = Color(0xFF1C1C1C);
}

const kFont = 'Mukta';

TextStyle km(double size,
        {FontWeight weight = FontWeight.w400,
        Color color = KmColors.text,
        double? height}) =>
    TextStyle(
        fontFamily: kFont,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height);

const w4 = FontWeight.w400;
const w6 = FontWeight.w600;
const w8 = FontWeight.w800;

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kFont,
    scaffoldBackgroundColor: KmColors.page,
    colorScheme: ColorScheme.fromSeed(
      seedColor: KmColors.green,
      primary: KmColors.green,
      surface: KmColors.page,
      error: KmColors.red,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
        fontFamily: kFont,
        bodyColor: KmColors.text,
        displayColor: KmColors.text),
  );
}
