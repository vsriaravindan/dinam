import 'formats.dart';
import 'tithi.dart';

/// Printed rasi palan words for 2025–2027 (one row per IST day, 12 rasis).
class RasiPalan {
  RasiPalan._();
  static final RasiPalan instance = RasiPalan._();

  List<String>? _words;
  List<List<int>>? _days;
  int _start = 0;

  bool get loaded => _words != null;

  void loadText(String text) {
    final lines = text.split(RegExp(r'\r?\n'));
    if (lines.length < 3) return;
    final p = lines[0].trim().split('-').map(int.parse).toList();
    _start = Tithi.utcMs(p[0], p[1], p[2], 0, 0) - istOffsetMs;
    final words = lines[1].split('|');
    final days = <List<int>>[];
    for (var i = 2; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      days.add(line.split(',').map(int.parse).toList());
    }
    _words = words;
    _days = days;
  }

  /// Printed word for [dayStartMs] (IST midnight) and rasi index, or null.
  String? publishedWord(int dayStartMs, int rasi) {
    final words = _words;
    final days = _days;
    if (words == null || days == null) return null;
    final offset = ((dayStartMs - _start) / 86400000).truncate();
    if (offset < 0 || offset >= days.length) return null;
    final row = days[offset];
    if (rasi < 0 || rasi >= row.length) return null;
    final idx = row[rasi];
    if (idx < 0 || idx >= words.length) return null;
    return words[idx];
  }

  static final List<String> paliLight =
      paliPool.where((w) => !paliHeavy.contains(w)).toList();

  static bool moonEase(int house) => const {1, 2, 3, 5, 7, 9, 10, 11}.contains(house);

  String paliWord(int house, int tithi) {
    final pool = moonEase(house) ? paliLight : paliHeavy;
    return pool[((house - 1) + (tithi - 1)) % pool.length];
  }
}
