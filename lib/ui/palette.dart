import 'package:material_ui/material_ui.dart';

/// Naal palette — palm-leaf paper by day, midnight indigo by night, with
/// kumkum vermilion, turmeric bronze and temple teal carrying meaning:
/// vermilion for caution, teal for auspicious, indigo for the sky.
///
/// Field names from 1.1.1 are kept so the shared form/sheet widgets keep
/// working; the new screens add `night`, `saffron`, `good` and `bad`.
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
    required this.night,
    required this.onNight,
    required this.nightSoft,
    required this.saffron,
    required this.good,
    required this.goodSoft,
    required this.bad,
    required this.badSoft,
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

  /// Deep indigo surface for hero panels (tithi, gochara score, chart grid).
  final Color night;
  final Color onNight;
  final Color nightSoft;

  /// Warm dawn accent for highlights and streaks.
  final Color saffron;

  final Color good;
  final Color goodSoft;
  final Color bad;
  final Color badSoft;

  Color get auspicious => good;
  Color get caution => bad;

  static const Palette light = Palette(
    dark: false,
    paper: Color(0xFFF6F0E4),
    cardBg: Color(0xFFFFFCF6),
    paperDeep: Color(0xFFEFE6D5),
    ink: Color(0xFF1B1E2E),
    text: Color(0xFF24283C),
    inkSoft: Color(0xFF6F6A5D),
    line: Color(0xFFE7DDC9),
    gold: Color(0xFFB0741E),
    goldDeep: Color(0xFF855512),
    lineStrong: Color(0xFFC7B99F),
    onGold: Color(0xFFFFFCF3),
    patina: Color(0xFF0E6360),
    patinaPale: Color(0xFFDCEDE8),
    vermilion: Color(0xFFC23E2C),
    indigo: Color(0xFF2E3273),
    indigoPale: Color(0xFFE3E2F3),
    goldPale: Color(0xFFF7E8CA),
    goldEdge: Color(0xFFE6CFA0),
    indigoEdge: Color(0xFFCBC9E5),
    night: Color(0xFF141A33),
    onNight: Color(0xFFFBF3E3),
    nightSoft: Color(0xFFA9B0D0),
    saffron: Color(0xFFE38B2E),
    good: Color(0xFF17704A),
    goodSoft: Color(0xFFDCEEE3),
    bad: Color(0xFFB3382A),
    badSoft: Color(0xFFF8E2DC),
  );

  static const Palette darkPalette = Palette(
    dark: true,
    paper: Color(0xFF0C1020),
    cardBg: Color(0xFF161C33),
    paperDeep: Color(0xFF1E2642),
    ink: Color(0xFFF4EDDF),
    text: Color(0xFFECE5D6),
    inkSoft: Color(0xFF9AA1BC),
    line: Color(0xFF28314F),
    gold: Color(0xFFE8B258),
    goldDeep: Color(0xFFF0C273),
    lineStrong: Color(0xFF566086),
    onGold: Color(0xFF17120A),
    patina: Color(0xFF64C7BC),
    patinaPale: Color(0xFF15302F),
    vermilion: Color(0xFFF27D66),
    indigo: Color(0xFFB2B6F2),
    indigoPale: Color(0xFF282E5C),
    goldPale: Color(0xFF3B2F17),
    goldEdge: Color(0xFF5A4825),
    indigoEdge: Color(0xFF3C437B),
    night: Color(0xFF1D2547),
    onNight: Color(0xFFFBF3E3),
    nightSoft: Color(0xFFA9B0D0),
    saffron: Color(0xFFF0A34A),
    good: Color(0xFF62C995),
    goodSoft: Color(0xFF153226),
    bad: Color(0xFFF27D66),
    badSoft: Color(0xFF3A1F1C),
  );

  /// High-contrast palettes used by Elder-friendly mode.
  static const Palette hcLight = Palette(
    dark: false,
    paper: Color(0xFFFFFFFF),
    cardBg: Color(0xFFFFFFFF),
    paperDeep: Color(0xFFF3EFE6),
    ink: Color(0xFF000000),
    text: Color(0xFF000000),
    inkSoft: Color(0xFF3A3A3A),
    line: Color(0xFFB8AD98),
    gold: Color(0xFF7A4A00),
    goldDeep: Color(0xFF5A3500),
    lineStrong: Color(0xFF6B604D),
    onGold: Color(0xFFFFFFFF),
    patina: Color(0xFF064D4A),
    patinaPale: Color(0xFFD8F0EC),
    vermilion: Color(0xFFA82310),
    indigo: Color(0xFF1A1F66),
    indigoPale: Color(0xFFE0E2FA),
    goldPale: Color(0xFFFCECC7),
    goldEdge: Color(0xFFB58B3D),
    indigoEdge: Color(0xFF9C9BCF),
    night: Color(0xFF0C1024),
    onNight: Color(0xFFFFFFFF),
    nightSoft: Color(0xFFE0E4F7),
    saffron: Color(0xFFFFB24D),
    good: Color(0xFF0A5C35),
    goodSoft: Color(0xFFD6F1E2),
    bad: Color(0xFF9C2114),
    badSoft: Color(0xFFFADDD7),
  );

  static const Palette hcDark = Palette(
    dark: true,
    paper: Color(0xFF000000),
    cardBg: Color(0xFF0A0D18),
    paperDeep: Color(0xFF141A2C),
    ink: Color(0xFFFFFFFF),
    text: Color(0xFFFFFFFF),
    inkSoft: Color(0xFFD7DBEE),
    line: Color(0xFF3D486C),
    gold: Color(0xFFFFD27A),
    goldDeep: Color(0xFFFFE0A3),
    lineStrong: Color(0xFF8A95C2),
    onGold: Color(0xFF000000),
    patina: Color(0xFF7FE3D6),
    patinaPale: Color(0xFF0F3D3A),
    vermilion: Color(0xFFFF9C8A),
    indigo: Color(0xFFC7CBFF),
    indigoPale: Color(0xFF252C65),
    goldPale: Color(0xFF42331A),
    goldEdge: Color(0xFF8D703B),
    indigoEdge: Color(0xFF5C64AD),
    night: Color(0xFF050712),
    onNight: Color(0xFFFFFFFF),
    nightSoft: Color(0xFFD7DBEE),
    saffron: Color(0xFFFFB24D),
    good: Color(0xFF8BEDB9),
    goodSoft: Color(0xFF0C3928),
    bad: Color(0xFFFF9C8A),
    badSoft: Color(0xFF4A1F1A),
  );

  static Palette of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hc = MediaQuery.maybeHighContrastOf(context) ?? false;
    if (hc) return dark ? hcDark : hcLight;
    return dark ? darkPalette : light;
  }

  /// Tinted soft background for a semantic tone.
  Color softFor(String tone) {
    switch (tone) {
      case 'good':
        return goodSoft;
      case 'bad':
        return badSoft;
      case 'gold':
        return goldPale;
      case 'indigo':
        return indigoPale;
      case 'teal':
        return patinaPale;
      default:
        return paperDeep;
    }
  }

  Color strongFor(String tone) {
    switch (tone) {
      case 'good':
        return good;
      case 'bad':
        return bad;
      case 'gold':
        return goldDeep;
      case 'indigo':
        return indigo;
      case 'teal':
        return patina;
      default:
        return ink;
    }
  }
}

/// Small caps / tracked label style (used by the older sheet components).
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
    sansStyle(size, weight: FontWeight.w600, em: em, color: color, height: height);

TextStyle displayStyle(double size, {double em = 0, Color? color, double? height, FontWeight? weight}) {
  return TextStyle(
    fontFamily: 'InstrumentSerif',
    fontSize: size,
    fontWeight: weight ?? FontWeight.w400,
    letterSpacing: em * size,
    color: color,
    height: height ?? 1.04,
  );
}

/// Tamil script text style (system Tamil font on Android).
TextStyle tamilStyle(double size, {Color? color, FontWeight? weight, double? height}) {
  return TextStyle(
    fontSize: size,
    fontWeight: weight ?? FontWeight.w500,
    color: color,
    height: height ?? 1.35,
  );
}

/// Label style for the new screens: sentence case, medium weight, gentle
/// tracking. No all-caps eyebrows.
TextStyle labelStyle(double size, {Color? color, bool strong = false}) => TextStyle(
      fontSize: size,
      fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
      letterSpacing: 0.1,
      color: color,
      height: 1.25,
    );
