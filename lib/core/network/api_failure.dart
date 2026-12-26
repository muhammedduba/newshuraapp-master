/// Why a call to the server did not give us what we asked for.
enum FailureKind { offline, credentials, server, refused, unknown }

class ApiFailure implements Exception {
  const ApiFailure(this.kind, [this.detail]);

  final FailureKind kind;
  final String? detail;

  /// Translation key for a short message the user can read.
  String get messageKey => switch (kind) {
        FailureKind.offline => 'no_internet_failure',
        FailureKind.credentials => 'email_or_password_incorrent',
        FailureKind.server => 'server_exception',
        FailureKind.refused => 'some_thing_went_wrong',
        FailureKind.unknown => 'unexpected_error',
      };

  @override
  String toString() => 'ApiFailure($kind${detail == null ? '' : ': $detail'})';
}
