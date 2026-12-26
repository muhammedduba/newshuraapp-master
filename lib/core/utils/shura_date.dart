import 'package:intl/intl.dart';

/// The server sends dates in a few human shapes:
///   "10:42 PM"                      today
///   "Yesterday / 10:42 PM"          yesterday
///   "14/03 - 10:42 PM"              this year (dd/MM)
///   "2024-03-14 / 10:42 PM"         older
/// This turns them into a DateTime (same rules as the old app, kept tolerant).
DateTime? parseShuraDate(String? raw, {DateTime? now}) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final n = now ?? DateTime.now();
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso.toLocal();
  try {
    if (s.toLowerCase().startsWith('yesterday')) {
      final y = n.subtract(const Duration(days: 1));
      final time = s.contains('/') ? s.substring(s.indexOf('/') + 1).trim() : s.substring(9).trim();
      final t = DateFormat('h:mm a', 'en_US').parse(time);
      return DateTime(y.year, y.month, y.day, t.hour, t.minute);
    }
    if (s.length <= 9) {
      final t = DateFormat('h:mm a', 'en_US').parse(s);
      return DateTime(n.year, n.month, n.day, t.hour, t.minute);
    }
    if (s.length <= 17) {
      final d = DateFormat('dd/MM - h:mm a', 'en_US').parse(s);
      return DateTime(n.year, d.month, d.day, d.hour, d.minute);
    }
    return DateFormat('yyyy-MM-dd / h:mm a', 'en_US').parse(s);
  } catch (_) {
    return null;
  }
}

/// Short, friendly label: "now", "12 min", "3:40 PM", "Yesterday", "Mar 14".
String friendlyDate(String? raw, {required String locale, required String Function(String) t, DateTime? now}) {
  final d = parseShuraDate(raw, now: now);
  if (d == null) return raw ?? '';
  final n = now ?? DateTime.now();
  final diff = n.difference(d);
  if (!diff.isNegative && diff.inMinutes < 1) return t('just_now');
  if (!diff.isNegative && diff.inMinutes < 60) return t('minutes_ago').replaceAll('{n}', '${diff.inMinutes}');
  final sameDay = d.year == n.year && d.month == n.month && d.day == n.day;
  if (sameDay) return DateFormat.jm(locale).format(d);
  final y = n.subtract(const Duration(days: 1));
  if (d.year == y.year && d.month == y.month && d.day == y.day) return t('yesterday');
  if (d.year == n.year) return DateFormat.MMMd(locale).format(d);
  return DateFormat.yMMMd(locale).format(d);
}

/// "Today", "Yesterday", or a date: used for section headers.
String dayLabel(DateTime d, {required String locale, required String Function(String) t, DateTime? now}) {
  final n = now ?? DateTime.now();
  if (d.year == n.year && d.month == n.month && d.day == n.day) return t('today');
  final y = n.subtract(const Duration(days: 1));
  if (d.year == y.year && d.month == y.month && d.day == y.day) return t('yesterday');
  return DateFormat.yMMMMd(locale).format(d);
}
