import 'tithi.dart';

class DashaCurrent {
  const DashaCurrent(this.maha, this.antar, this.antarEnd, this.mahaEnd);
  final String maha;
  final String antar;
  final int antarEnd;
  final int mahaEnd;
}

/// Vimshottari mahadasha / antardasha from the janma nakshatra.
class Dasha {
  Dasha._();
  static final Dasha instance = Dasha._();

  static const double day = 8.64e7;
  static const double yearDays = 365.2425;
  static const List<String> lords = [
    'Ketu', 'Sukran', 'Suryan', 'Chandran', 'Sevvai', 'Rahu', 'Guru', 'Sani', 'Budhan',
  ];
  static const List<double> years = [7.0, 20.0, 6.0, 10.0, 7.0, 18.0, 16.0, 19.0, 17.0];

  DashaCurrent? current(int birthMs, int nakIndex, int nowMs) {
    if (birthMs <= 0 || nakIndex < 0) return null;
    final span = Tithi.instance.nakshatraSpanFor(birthMs);
    final from = span[0];
    final to = span[1];
    if (to <= from) return null;
    var travelled = (birthMs - from) / (to - from);
    if (travelled < 0.0) travelled = 0.0;
    if (travelled > 1.0) travelled = 1.0;
    final first = nakIndex % 9;
    var start = birthMs;
    var idx = first;
    var yrs = years[first] * (1.0 - travelled);
    var guard = 0;
    while (guard < 400) {
      final lengthMs = (yearDays * yrs * day).toInt();
      final end = start + lengthMs;
      if (nowMs < end) {
        var at = start;
        var sub = idx;
        for (var k = 0; k < 9; k++) {
          final subMs = (lengthMs * (years[sub] / 120.0)).toInt();
          final subEnd = k == 8 ? end : at + subMs;
          if (nowMs < subEnd) {
            return DashaCurrent(lords[idx], lords[sub], subEnd, end);
          }
          at = subEnd;
          sub = (sub + 1) % 9;
        }
        return DashaCurrent(lords[idx], lords[idx], end, end);
      }
      start = end;
      idx = (idx + 1) % 9;
      yrs = years[idx];
      guard++;
    }
    return null;
  }

  int? mahaEnd(int birthMs, int nakIndex, int nowMs) => current(birthMs, nakIndex, nowMs)?.mahaEnd;
}
