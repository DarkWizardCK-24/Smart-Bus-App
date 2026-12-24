import 'package:intl/intl.dart';

/// Formatting helpers. All money is integer paise; all display times are IST.
class Fmt {
  const Fmt._();

  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  static final NumberFormat _rupeeWhole = NumberFormat.currency(
      locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final NumberFormat _rupeeExact = NumberFormat.currency(
      locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  /// 12000 → "₹120", 12050 → "₹120.50", 12345600 → "₹1,23,456".
  static String money(int? paise) {
    if (paise == null) return '—';
    if (paise % 100 == 0) return _rupeeWhole.format(paise ~/ 100);
    return _rupeeExact.format(paise / 100);
  }

  /// Converts any instant into a wall-clock DateTime in IST (fields are IST).
  static DateTime toIst(DateTime instant) {
    final utc = instant.toUtc().add(istOffset);
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute,
        utc.second);
  }

  static DateTime? parse(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  /// "07:25"
  static String time(DateTime? instant) =>
      instant == null ? '--:--' : DateFormat('HH:mm').format(toIst(instant));

  /// "7:25 AM"
  static String time12(DateTime? instant) =>
      instant == null ? '--' : DateFormat('h:mm a').format(toIst(instant));

  /// "Tue, 15 Dec"
  static String dayShort(DateTime? instant) =>
      instant == null ? '' : DateFormat('EEE, d MMM').format(toIst(instant));

  /// "15 Dec 2026"
  static String date(DateTime? instant) =>
      instant == null ? '' : DateFormat('d MMM yyyy').format(toIst(instant));

  /// "15 Dec 2026, 07:25"
  static String dateTime(DateTime? instant) => instant == null
      ? ''
      : DateFormat('d MMM yyyy, HH:mm').format(toIst(instant));

  /// A validity window: "22:20 – 23:50, 14 Dec 2026" on one day,
  /// "14 Dec, 22:20 – 15 Dec 2026, 03:00" when it crosses midnight (IST).
  static String window(DateTime from, DateTime until) {
    final a = toIst(from), b = toIst(until);
    if (a.year == b.year && a.month == b.month && a.day == b.day) {
      return '${time(from)} – ${time(until)}, ${date(from)}';
    }
    return '${DateFormat('d MMM, HH:mm').format(a)} – ${dateTime(until)}';
  }

  /// Formats a service date string "2026-12-15" → "Tue, 15 Dec 2026".
  static String serviceDate(String? ymd) {
    if (ymd == null || ymd.isEmpty) return '';
    final d = DateTime.tryParse(ymd);
    if (d == null) return ymd;
    return DateFormat('EEE, d MMM yyyy').format(d);
  }

  /// "YYYY-MM-DD" of a calendar date (no timezone math).
  static String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// Today's calendar date in IST.
  static DateTime todayIst([DateTime? now]) {
    final ist = toIst(now ?? DateTime.now());
    return DateTime(ist.year, ist.month, ist.day);
  }

  /// 110 → "1h 50m", 45 → "45m".
  static String duration(int? minutes) {
    if (minutes == null) return '—';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// 90000 → "90 km", 1500 → "1.5 km", 800 → "800 m".
  static String distance(int? metres) {
    if (metres == null) return '—';
    if (metres < 1000) return '$metres m';
    final km = metres / 1000;
    return km == km.roundToDouble()
        ? '${km.toStringAsFixed(0)} km'
        : '${km.toStringAsFixed(1)} km';
  }

  /// "just now", "45s ago", "3m ago", "2h ago".
  static String ago(int? seconds) {
    if (seconds == null) return '';
    if (seconds < 5) return 'just now';
    if (seconds < 60) return '${seconds}s ago';
    if (seconds < 3600) return '${seconds ~/ 60}m ago';
    return '${seconds ~/ 3600}h ago';
  }

  static String plural(int n, String one, [String? many]) =>
      '$n ${n == 1 ? one : (many ?? '${one}s')}';

  /// Formats an instant as UTC ISO-8601 with an explicit `+00:00` offset.
  static String isoUtcWithOffset(DateTime instant) {
    final u = instant.toUtc();
    final s = u.toIso8601String(); // ends with Z
    return '${s.substring(0, s.length - 1)}+00:00';
  }
}
