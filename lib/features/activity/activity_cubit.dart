import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/activity.dart';
import '../../data/repositories/activity_repository.dart';
import '../common/paged.dart';

class ActivityCubit extends Cubit<Paged<ActivityGroup>> {
  ActivityCubit(this._repo) : super(const Paged());
  final ActivityRepository _repo;
  static const pageSize = 10;

  Future<void> load() async {
    emit(state.copyWith(loading: state.items.isEmpty, clearFailure: true));
    try {
      final items = await _repo.activities();
      emit(Paged(items: items, loading: false, end: items.length < pageSize));
    } catch (e) {
      emit(state.copyWith(loading: false, failure: asFailure(e)));
    }
  }

  Future<void> more() async {
    if (state.loading || state.loadingMore || state.end) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final next = await _repo.activities(skip: state.items.length);
      emit(state.copyWith(items: [...state.items, ...next], loadingMore: false, end: next.length < pageSize));
    } catch (_) {
      emit(state.copyWith(loadingMore: false, end: true));
    }
  }
}
