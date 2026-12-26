/// Tolerant readers: the server sometimes sends numbers as strings and
/// strings as numbers.
String? jStr(Object? v) => v == null ? null : (v is String ? v : v.toString());

int? jInt(Object? v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is bool) return v ? 1 : 0;
  return int.tryParse(v.toString());
}

bool jBool(Object? v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().toLowerCase();
  return s == 'true' || s == '1';
}

List<T> jList<T>(Object? v, T Function(Map<String, dynamic>) f) {
  if (v is! List) return <T>[];
  return [for (final e in v) if (e is Map<String, dynamic>) f(e)];
}

Map<String, dynamic>? jMap(Object? v) => v is Map<String, dynamic> ? v : null;
