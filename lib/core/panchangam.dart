import 'tithi.dart';

/// Kalam and Gowri panchangam arithmetic, ported from Dinam.
class Panchangam {
  Panchangam._();
  static final Panchangam instance = Panchangam._();

  static const List<int> rahu = [8, 2, 7, 5, 6, 4, 3];
  static const List<int> yama = [5, 4, 3, 2, 1, 7, 6];
  static const List<int> kuli = [7, 6, 5, 4, 3, 2, 1];

  static const List<List<String>> gowriRows = [
    ['Uthi', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Uthi', 'Amirtham', 'Rogam', 'Labam'],
    ['Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Sugam', 'Soram', 'Uthi', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam'],
    ['Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam'],
    ['Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham', 'Uthi', 'Amirtham', 'Rogam', 'Uthi', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Visham'],
    ['Dhanam', 'Sugam', 'Soram', 'Uthi', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Amirtham', 'Visham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi'],
    ['Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham'],
    ['Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam', 'Labam', 'Dhanam', 'Sugam', 'Labam', 'Dhanam', 'Sugam', 'Soram', 'Uthi', 'Visham', 'Amirtham', 'Rogam'],
  ];

  static const Set<String> auspicious = {'Amirtham', 'Uthi', 'Labam', 'Dhanam', 'Sugam'};

  /// Sunday = 0 … Saturday = 6.
  int weekdayIndex(int ms) => Tithi.local(ms).weekday % 7;

  Span _octant(int sunrise, int sunset, int oneBased) {
    final len = (sunset - sunrise) / 8.0;
    final start = sunrise + ((oneBased - 1) * len).truncate();
    return Span('', start, start + len.truncate());
  }

  (Span, Span, Span) kalam(int ms, int sunrise, int sunset) {
    final d = weekdayIndex(ms);
    final r = _octant(sunrise, sunset, rahu[d]);
    final y = _octant(sunrise, sunset, yama[d]);
    final k = _octant(sunrise, sunset, kuli[d]);
    return (
      Span('Rahu kalam', r.start, r.end),
      Span('Yamagandam', y.start, y.end),
      Span('Kuligai', k.start, k.end),
    );
  }

  Span abhijit(int sunrise, int sunset) {
    final noon = (sunrise + sunset) ~/ 2;
    return Span('Abhijit', noon - 1440000, noon + 1440000);
  }

  bool isAuspicious(String name) => auspicious.contains(name);

  List<Span> gowri(int ms, int sunrise, int sunset, int nextSunrise) {
    final row = gowriRows[weekdayIndex(ms)];
    final out = <Span>[];
    final dayLen = (sunset - sunrise) / 8.0;
    for (var i = 0; i < 8; i++) {
      final s = sunrise + (i * dayLen).truncate();
      out.add(Span(row[i], s, s + dayLen.truncate()));
    }
    final nightLen = (nextSunrise - sunset) / 8.0;
    for (var i = 0; i < 8; i++) {
      final s = sunset + (i * nightLen).truncate();
      out.add(Span(row[i + 8], s, s + nightLen.truncate()));
    }
    return out;
  }
}
