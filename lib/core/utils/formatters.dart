// Formatage (français, FCFA) et conversion sûre des valeurs renvoyées par
// Supabase (les colonnes numériques arrivent en int OU en double, les dates
// en chaîne ISO 8601).

const String _nbsp = ' ';

// ─── Conversion sûre ─────────────────────────────────────────────────────────

/// Convertit une valeur JSON (int, double, String, null) en double.
double asDouble(Object? value, [double fallback = 0]) =>
    asDoubleOrNull(value) ?? fallback;

/// Comme [asDouble] mais renvoie null si la valeur est absente/invalide.
double? asDoubleOrNull(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
  return null;
}

/// Convertit une valeur JSON (int, double, String, null) en int.
int asInt(Object? value, [int fallback = 0]) => asIntOrNull(value) ?? fallback;

/// Comme [asInt] mais renvoie null si la valeur est absente/invalide.
int? asIntOrNull(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) {
    final s = value.trim();
    return int.tryParse(s) ?? double.tryParse(s.replaceAll(',', '.'))?.round();
  }
  return null;
}

/// Convertit une valeur JSON en chaîne non vide, ou null.
String? asStringOrNull(Object? value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

/// Convertit une date (DateTime, chaîne ISO 8601, millisecondes) en
/// [DateTime] local, ou null.
DateTime? asDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value).toLocal();
  }
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim())?.toLocal();
  }
  return null;
}

/// Convertit une ligne Supabase en `Map<String, dynamic>` (ou null).
Map<String, dynamic>? asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

/// Convertit une réponse Supabase en liste de `Map<String, dynamic>`.
List<Map<String, dynamic>> asMapList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final e in value)
      if (e is Map) Map<String, dynamic>.from(e),
  ];
}

// ─── Formatage ───────────────────────────────────────────────────────────────

/// Formatage pour l'affichage : montants FCFA, nombres, dates en français.
class Fmt {
  Fmt._();

  static const String currency = 'FCFA';

  static const List<String> _months = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet',
    'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];
  static const List<String> _monthsShort = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août',
    'sept.', 'oct.', 'nov.', 'déc.',
  ];
  static const List<String> _weekdaysShort = [
    'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.',
  ];

  /// Nom du mois (1 = janvier).
  static String monthName(int month, {bool short = false}) {
    final i = (month - 1).clamp(0, 11);
    return short ? _monthsShort[i] : _months[i];
  }

  /// Première lettre en majuscule.
  static String capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// 1500000 → « 1 500 000 » (espaces insécables), 12.5 → « 12,5 ».
  static String number(Object? value, {int decimals = 0}) {
    final v = asDoubleOrNull(value) ?? 0;
    if (v.isNaN || v.isInfinite) return '0';
    final fixed = v.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}$_nbsp',
    );
    final dec = decimals > 0 && parts.length > 1 ? ',${parts[1]}' : '';
    // Pas de « -0 » quand l'arrondi donne zéro.
    final negative = v < 0 && double.parse(fixed) != 0;
    return '${negative ? '-' : ''}$intPart$dec';
  }

  /// 150000 → « 150 000 FCFA ».
  static String price(Object? value, {bool withCurrency = true}) =>
      withCurrency ? '${number(value)}$_nbsp$currency' : number(value);

  /// Montant abrégé : 950 → « 950 », 150000 → « 150k », 1500000 → « 1,5M »,
  /// 2000000000 → « 2Md ».
  static String compact(Object? value, {bool withCurrency = false}) {
    final v = asDoubleOrNull(value) ?? 0;
    final a = v.abs();
    const units = [(1e9, 'Md'), (1e6, 'M'), (1e3, 'k')];
    String out = number(v);
    for (var i = 0; i < units.length; i++) {
      final (div, suffix) = units[i];
      if (a >= div) {
        final rounded = (v / div * 10).round() / 10;
        // 999 999 → « 1M » plutôt que « 1000k ».
        if (rounded.abs() >= 1000 && i > 0) {
          final (pDiv, pSuffix) = units[i - 1];
          out = '${_short(v / pDiv)}$pSuffix';
        } else {
          out = '${_short(rounded)}$suffix';
        }
        break;
      }
    }
    return withCurrency ? '$out$_nbsp$currency' : out;
  }

  static String _short(double v) {
    final r = (v * 10).round() / 10;
    final s = r == r.truncateToDouble()
        ? r.toStringAsFixed(0)
        : r.toStringAsFixed(1);
    return s.replaceAll('.', ',');
  }

  /// Pourcentage : 0.153 → « 15 % » (ou 15.3 → « 15 % » si [isRatio] = false).
  static String percent(Object? value, {bool isRatio = true, int decimals = 0}) {
    final v = asDoubleOrNull(value) ?? 0;
    return '${number(isRatio ? v * 100 : v, decimals: decimals)}$_nbsp%';
  }

  /// « 12 mars 2026 ».
  static String date(Object? value, {String fallback = '—'}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  /// « 12 mars » (année omise si c'est l'année en cours).
  static String dayMonth(Object? value, {String fallback = '—', DateTime? now}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    final n = now ?? DateTime.now();
    return d.year == n.year
        ? '${d.day} ${_months[d.month - 1]}'
        : '${d.day} ${_monthsShort[d.month - 1]} ${d.year}';
  }

  /// « 12/03/2026 ».
  static String dateNumeric(Object? value, {String fallback = '—'}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    return '${_two(d.day)}/${_two(d.month)}/${d.year}';
  }

  /// « mars 2026 ».
  static String monthYear(Object? value, {String fallback = '—'}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    return '${_months[d.month - 1]} ${d.year}';
  }

  /// « 14:05 ».
  static String time(Object? value, {String fallback = ''}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    return '${_two(d.hour)}:${_two(d.minute)}';
  }

  /// « 12 mars 2026 à 14:05 ».
  static String dateTime(Object? value, {String fallback = '—'}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    return '${date(d)} à ${time(d)}';
  }

  /// Temps relatif : « à l'instant », « il y a 5 min », « il y a 3 h »,
  /// « hier », « il y a 4 j », sinon la date.
  static String relative(Object? value, {DateTime? now, String fallback = ''}) {
    final d = asDateTime(value);
    if (d == null) return fallback;
    final n = now ?? DateTime.now();
    final diff = n.difference(d);
    if (diff.isNegative || diff.inSeconds < 60) return "à l'instant";
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24 && _sameDay(d, n)) return 'il y a ${diff.inHours} h';
    if (_sameDay(d, n.subtract(const Duration(days: 1)))) return 'hier';
    if (diff.inDays < 7) return 'il y a ${diff.inDays < 1 ? 1 : diff.inDays} j';
    return dayMonth(d, now: n);
  }

  /// Horodatage compact pour les listes de conversations : « 14:05 »
  /// aujourd'hui, « Hier », « lun. » cette semaine, sinon « 12/03 ».
  static String chatTimestamp(Object? value, {DateTime? now}) {
    final d = asDateTime(value);
    if (d == null) return '';
    final n = now ?? DateTime.now();
    if (_sameDay(d, n)) return time(d);
    if (_sameDay(d, n.subtract(const Duration(days: 1)))) return 'Hier';
    if (n.difference(d).inDays < 7) return _weekdaysShort[d.weekday - 1];
    return d.year == n.year
        ? '${_two(d.day)}/${_two(d.month)}'
        : dateNumeric(d);
  }

  /// Séparateur de jour dans une conversation : « Aujourd'hui », « Hier »,
  /// « Lundi 12 mars ».
  static String daySeparator(Object? value, {DateTime? now}) {
    final d = asDateTime(value);
    if (d == null) return '';
    final n = now ?? DateTime.now();
    if (_sameDay(d, n)) return "Aujourd'hui";
    if (_sameDay(d, n.subtract(const Duration(days: 1)))) return 'Hier';
    return capitalize(dayMonth(d, now: n));
  }

  /// Numéro camerounais lisible : « 690123456 » → « +237 6 90 12 34 56 ».
  static String phone(Object? value) {
    final raw = asStringOrNull(value);
    if (raw == null) return '';
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('237') && digits.length == 12) {
      digits = digits.substring(3);
    }
    if (digits.length != 9) return raw;
    return '+237 ${digits[0]} ${digits.substring(1, 3)} '
        '${digits.substring(3, 5)} ${digits.substring(5, 7)} '
        '${digits.substring(7, 9)}';
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
