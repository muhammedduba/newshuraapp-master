import '../../core/network/api_failure.dart';
import '../../core/storage/local_store.dart';

/// Runs a request; on success keeps a copy, when offline answers from the
/// copy (the old app did the same with ObjectBox).
Future<T> withCache<T>(
  LocalStore store,
  String name,
  Future<Object?> Function() fetch,
  T Function(Object? payload) parse,
) async {
  try {
    final payload = await fetch();
    await store.cache(name, payload);
    return parse(payload);
  } on ApiFailure catch (f) {
    if (f.kind == FailureKind.offline) {
      final copy = store.cached(name);
      if (copy != null) return parse(copy);
    }
    rethrow;
  }
}
