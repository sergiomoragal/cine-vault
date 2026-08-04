/// Formateadores de fechas, números y duración.
class Formatters {
  Formatters._();

  static String minutesToHours(int minutes) {
    if (minutes <= 0) return '—';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// Formatea una fecha ISO 8601 ('2024-05-15') según el locale.
  static String? isoDate(String? iso, String locale) {
    if (iso == null || iso.isEmpty) return null;
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return iso;
    return formatDate(DateTime(year, month, day), locale);
  }

  static String formatDate(DateTime date, String locale) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthShort(locale, date.month);
    final year = date.year.toString();
    return locale == 'es' ? '$day $month, $year' : '$month $day, $year';
  }

  static String formatDateShort(DateTime date, String locale) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthShort(locale, date.month);
    return locale == 'es' ? '$day $month' : '$month $day';
  }

  static String _monthShort(String locale, int month) {
    const es = ['', 'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    const en = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return (locale == 'es' ? es : en)[month];
  }
}
