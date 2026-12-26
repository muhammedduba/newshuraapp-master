/// Formats dates the way the Shura server sends them:
///   today       "10:42 PM"
///   yesterday   "Yesterday / 10:42 PM"
///   this year   "14/03 - 10:42 PM"
///   older       "2024-03-14 / 10:42 PM"
String shuraDate(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final time = '$h12:${two(d.minute)} ${d.hour < 12 ? 'AM' : 'PM'}';
  bool same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  if (same(d, n)) return time;
  if (same(d, n.subtract(const Duration(days: 1)))) return 'Yesterday / $time';
  if (d.year == n.year) return '${two(d.day)}/${two(d.month)} - $time';
  return '${d.year}-${two(d.month)}-${two(d.day)} / $time';
}
