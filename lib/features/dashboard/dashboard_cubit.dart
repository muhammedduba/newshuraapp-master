import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/paged.dart';

class DashboardState {
  const DashboardState({this.filter = DashboardFilter.newDiscussions, this.lists = const {}});
  final DashboardFilter filter;
  final Map<DashboardFilter, Paged<Discussion>> lists;

  Paged<Discussion> get current => lists[filter] ?? const Paged();

  DashboardState copyWith({DashboardFilter? filter, Map<DashboardFilter, Paged<Discussion>>? lists}) =>
      DashboardState(filter: filter ?? this.filter, lists: lists ?? this.lists);
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repo) : super(const DashboardState());
  final DiscussionRepository _repo;

  void _put(DashboardFilter f, Paged<Discussion> v) => emit(state.copyWith(lists: {...state.lists, f: v}));

  Future<void> select(DashboardFilter f) async {
    emit(state.copyWith(filter: f));
    if (state.lists[f] == null) await refresh();
  }

  Future<void> refresh() async {
    final f = state.filter;
    final had = state.lists[f];
    _put(f, (had ?? const Paged<Discussion>()).copyWith(loading: had == null || had.items.isEmpty, clearFailure: true));
    try {
      final items = await _repo.dashboard(f);
      _put(f, Paged(items: items, loading: false, end: items.length < DiscussionRepository.pageSize));
    } catch (e) {
      _put(f, (state.lists[f] ?? const Paged<Discussion>()).copyWith(loading: false, failure: asFailure(e)));
    }
  }

  Future<void> more() async {
    final f = state.filter;
    final cur = state.current;
    if (cur.loading || cur.loadingMore || cur.end) return;
    _put(f, cur.copyWith(loadingMore: true));
    try {
      final next = await _repo.dashboard(f, skip: cur.items.length);
      _put(f, cur.copyWith(items: [...cur.items, ...next], loadingMore: false, end: next.length < DiscussionRepository.pageSize));
    } catch (e) {
      _put(f, cur.copyWith(loadingMore: false, end: true));
    }
  }

  /// After replying from the replies page the count changes here too.
  void bumpReplies(String discussionId, int count) {
    final next = <DashboardFilter, Paged<Discussion>>{};
    state.lists.forEach((k, v) {
      next[k] = v.copyWith(items: [for (final d in v.items) d.sId == discussionId ? d.copyWith(repliesCount: count, unread: 0) : d]);
    });
    emit(state.copyWith(lists: next));
  }
}
