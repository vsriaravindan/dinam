import 'package:material_ui/material_ui.dart';

/// Dinam's two palettes, light and dark.
class Palette {
  const Palette({
    required this.dark,
    required this.paper,
    required this.cardBg,
    required this.paperDeep,
    required this.ink,
    required this.text,
    required this.inkSoft,
    required this.line,
    required this.gold,
    required this.goldDeep,
    required this.lineStrong,
    required this.onGold,
    required this.patina,
    required this.patinaPale,
    required this.vermilion,
    required this.indigo,
    required this.indigoPale,
    required this.goldPale,
    required this.goldEdge,
    required this.indigoEdge,
  });

  final bool dark;
  final Color paper;
  final Color cardBg;
  final Color paperDeep;
  final Color ink;
  final Color text;
  final Color inkSoft;
  final Color line;
  final Color gold;
  final Color goldDeep;
  final Color lineStrong;
  final Color onGold;
  final Color patina;
  final Color patinaPale;
  final Color vermilion;
  final Color indigo;
  final Color indigoPale;
  final Color goldPale;
  final Color goldEdge;
  final Color indigoEdge;

  static const Palette light = Palette(
    dark: false,
    paper: Color(0xFFFAFAFA),
    cardBg: Color(0xFFFFFFFF),
    paperDeep: Color(0xFFF1F1F1),
    ink: Color(0xFF0D0D0D),
    text: Color(0xFF1A1A1A),
    inkSoft: Color(0xFF6B6B6B),
    line: Color(0xFFE6E6E6),
    gold: Color(0xFFE0A93B),
    goldDeep: Color(0xFFA07600),
    lineStrong: Color(0xFF8A8A8A),
    onGold: Color(0xFF1A1408),
    patina: Color(0xFF2E6B6B),
    patinaPale: Color(0xFFE7F0EE),
    vermilion: Color(0xFFB33A2B),
    indigo: Color(0xFF3E3A6B),
    indigoPale: Color(0xFFDEDAF2),
    goldPale: Color(0xFFF8E4BC),
    goldEdge: Color(0xFFEBCF97),
    indigoEdge: Color(0xFFC9C4E4),
  );

  static const Palette darkPalette = Palette(
    dark: true,
    paper: Color(0xFF000000),
    cardBg: Color(0xFF17171C),
    paperDeep: Color(0xFF1E1E25),
    ink: Color(0xFFF3F1EA),
    text: Color(0xFFE7E4DD),
    inkSoft: Color(0xFF9C978C),
    line: Color(0xFF2B2B33),
    gold: Color(0xFFE8B84B),
    goldDeep: Color(0xFFE8B84B),
    lineStrong: Color(0xFF6A6A72),
    onGold: Color(0xFF1A1408),
    patina: Color(0xFF6FC0B8),
    patinaPale: Color(0xFF15292A),
    vermilion: Color(0xFFE07A69),
    indigo: Color(0xFFABA5E2),
    indigoPale: Color(0xFF2E2850),
    goldPale: Color(0xFF3F2E12),
    goldEdge: Color(0xFF5C4A22),
    indigoEdge: Color(0xFF3A3558),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPalette : light;
}

/// Text style shortcuts matching the original Android faces and tracking
/// (tracking is given in em like Android's `letterSpacing`, converted to px).
TextStyle monoStyle(double size,
    {FontWeight weight = FontWeight.w400, double em = 0, Color? color, double? height}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    fontWeight: weight,
    letterSpacing: em * size,
    color: color,
    height: height,
  );
}

TextStyle sansStyle(double size,
    {FontWeight weight = FontWeight.w400, double em = 0, Color? color, double? height}) {
  return TextStyle(
    fontSize: size,
    fontWeight: weight,
    letterSpacing: em * size,
    color: color,
    height: height,
  );
}

TextStyle mediumStyle(double size, {double em = 0, Color? color, double? height}) =>
    sansStyle(size, weight: FontWeight.w500, em: em, color: color, height: height);

TextStyle displayStyle(double size, {double em = 0, Color? color, double? height}) {
  return TextStyle(
    fontFamily: 'InstrumentSerif',
    fontSize: size,
    fontWeight: FontWeight.w400,
    letterSpacing: em * size,
    color: color,
    height: height,
  );
}
