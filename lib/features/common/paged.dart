import 'package:equatable/equatable.dart';

import '../../core/network/api_failure.dart';

/// A list that loads page by page.
class Paged<T> extends Equatable {
  const Paged({this.items = const [], this.loading = true, this.loadingMore = false, this.end = false, this.failure});

  final List<T> items;
  final bool loading;
  final bool loadingMore;
  final bool end;
  final ApiFailure? failure;

  Paged<T> copyWith({List<T>? items, bool? loading, bool? loadingMore, bool? end, ApiFailure? failure, bool clearFailure = false}) => Paged<T>(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        end: end ?? this.end,
        failure: clearFailure ? null : (failure ?? this.failure),
      );

  @override
  List<Object?> get props => [items, loading, loadingMore, end, failure?.kind];
}

ApiFailure asFailure(Object e) => e is ApiFailure ? e : ApiFailure(FailureKind.unknown, e.toString());
