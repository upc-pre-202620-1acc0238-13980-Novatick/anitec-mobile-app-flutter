/// Civil dates are `yyyy-MM-dd` strings, never device instants.
abstract final class CivilDates {
  static String of(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static String today() => of(DateTime.now());

  static DateTime? parse(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final parsed = DateTime.tryParse('${value}T00:00:00Z');
    if (parsed == null || of(parsed) != value) return null;
    return parsed;
  }

  static bool valid(String value) => parse(value) != null;

  /// `d MMM yyyy` for Spanish, `MMM d, yyyy` for English, in UTC.
  static String label(String value, String locale) {
    final date = parse(value);
    if (date == null) return value;
    const monthsEs = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return locale.startsWith('es')
        ? '${date.day} ${monthsEs[date.month - 1]} ${date.year}'
        : '${monthsEn[date.month - 1]} ${date.day}, ${date.year}';
  }
}

abstract final class Instants {
  static final RegExp _wire = RegExp(
    r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})(?:\.(\d{1,9}))?Z$',
  );

  /// Parses a UTC wire timestamp, preserving millisecond precision.
  static int? parse(String value) {
    final match = _wire.firstMatch(value);
    if (match == null) return null;
    final fraction = (match.group(2) ?? '').padRight(3, '0').substring(0, 3);
    final parsed = DateTime.tryParse('${match.group(1)}.$fraction' 'Z');
    return parsed?.millisecondsSinceEpoch;
  }

  static String wire(int millis) {
    final value = DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
    return '${CivilDates.of(value)}T'
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}:'
        '${value.second.toString().padLeft(2, '0')}Z';
  }

  /// `yyyy-MM-dd HH:mm` in a device zone, rejecting non-roundtripping DST gaps.
  static DateTime? local(String date, String time, {DateTime? now}) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
        !RegExp(r'^\d{2}:\d{2}$').hasMatch(time)) {
      return null;
    }
    final parsed = DateTime.tryParse('${date}T$time:00');
    if (parsed == null) return null;
    final formatted = '${CivilDates.of(parsed)} '
        '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
    if (formatted != '$date $time') return null;
    return parsed;
  }
}

bool isUuid(String? value) {
  if (value == null) return false;
  final lower = value.toLowerCase();
  if (value != lower) return false;
  return RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$').hasMatch(value);
}
