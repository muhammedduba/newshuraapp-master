import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/paged.dart';

class DiscussionsCubit extends Cubit<Paged<Discussion>> {
  DiscussionsCubit(this._repo, this.pageId) : super(const Paged());
  final DiscussionRepository _repo;
  final String pageId;

  /// The id the old app sent when a file starts a new discussion.
  static const newDiscussionId = 'newDiscussion';

  Future<void> load() async {
    emit(state.copyWith(loading: state.items.isEmpty, clearFailure: true));
    try {
      final items = await _repo.forPage(pageId);
      emit(Paged(items: items, loading: false, end: true));
    } catch (e) {
      emit(state.copyWith(loading: false, failure: asFailure(e)));
    }
  }

  Future<bool> add(String text) async {
    try {
      final d = await _repo.add(pageId, text);
      emit(state.copyWith(items: [d, ...state.items]));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> attach(String path) async {
    try {
      await _repo.upload(pageId: pageId, discussionId: newDiscussionId, filePath: path);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Lock an open discussion; archive a locked one (archived ones leave the list).
  Future<bool> advanceState(Discussion d) async {
    final id = d.sId;
    if (id == null) return false;
    final next = d.isLocked ? DiscussionState.archived : DiscussionState.locked;
    final before = state.items;
    emit(state.copyWith(items: [
      for (final x in state.items)
        if (x.sId != id) x else if (next != DiscussionState.archived) x.copyWith(state: next),
    ]));
    try {
      await _repo.setState(id, next);
      return true;
    } catch (_) {
      emit(state.copyWith(items: before));
      return false;
    }
  }

  Future<bool> move(Discussion d, String toPageId) async {
    final id = d.sId;
    if (id == null || toPageId == pageId) return false;
    final before = state.items;
    emit(state.copyWith(items: [for (final x in state.items) if (x.sId != id) x]));
    try {
      await _repo.move(id, toPageId);
      return true;
    } catch (_) {
      emit(state.copyWith(items: before));
      return false;
    }
  }

  void repliesChanged(String id, int count) {
    emit(state.copyWith(items: [for (final x in state.items) x.sId == id ? x.copyWith(repliesCount: count, unread: 0) : x]));
  }
}
