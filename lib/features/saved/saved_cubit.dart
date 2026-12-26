import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/activity.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/files_repository.dart';
import '../common/paged.dart';

class SavedState {
  const SavedState({this.tab = 0, this.bookmarks = const Paged(), this.recent = const Paged(), this.removed = const {}});
  final int tab;
  final Paged<SavedItem> bookmarks;
  final Paged<SavedItem> recent;

  /// Bookmarks the user just took off (kept in the list, shown faded, so an
  /// accidental tap can be undone).
  final Set<String> removed;

  SavedState copyWith({int? tab, Paged<SavedItem>? bookmarks, Paged<SavedItem>? recent, Set<String>? removed}) => SavedState(
        tab: tab ?? this.tab,
        bookmarks: bookmarks ?? this.bookmarks,
        recent: recent ?? this.recent,
        removed: removed ?? this.removed,
      );
}

class SavedCubit extends Cubit<SavedState> {
  SavedCubit(this._activity, this._files) : super(const SavedState());
  final ActivityRepository _activity;
  final FilesRepository _files;
  static const pageSize = 20;

  void select(int tab) {
    emit(state.copyWith(tab: tab));
    if (tab == 1 && state.recent.items.isEmpty && state.recent.loading) loadRecent();
  }

  Future<void> refresh() => state.tab == 0 ? loadBookmarks() : loadRecent();

  Future<void> loadBookmarks() async {
    emit(state.copyWith(bookmarks: state.bookmarks.copyWith(loading: state.bookmarks.items.isEmpty, clearFailure: true), removed: {}));
    try {
      final items = await _activity.bookmarks();
      emit(state.copyWith(bookmarks: Paged(items: items, loading: false, end: items.length < pageSize)));
    } catch (e) {
      emit(state.copyWith(bookmarks: state.bookmarks.copyWith(loading: false, failure: asFailure(e))));
    }
  }

  Future<void> loadRecent() async {
    emit(state.copyWith(recent: state.recent.copyWith(loading: state.recent.items.isEmpty, clearFailure: true)));
    try {
      final items = await _activity.recent();
      emit(state.copyWith(recent: Paged(items: items, loading: false, end: items.length < pageSize)));
    } catch (e) {
      emit(state.copyWith(recent: state.recent.copyWith(loading: false, failure: asFailure(e))));
    }
  }

  Future<void> more() async {
    final cur = state.tab == 0 ? state.bookmarks : state.recent;
    if (cur.loading || cur.loadingMore || cur.end) return;
    void put(Paged<SavedItem> v) => emit(state.tab == 0 ? state.copyWith(bookmarks: v) : state.copyWith(recent: v));
    put(cur.copyWith(loadingMore: true));
    try {
      final next = state.tab == 0 ? await _activity.bookmarks(skip: cur.items.length) : await _activity.recent(skip: cur.items.length);
      put(cur.copyWith(items: [...cur.items, ...next], loadingMore: false, end: next.length < pageSize));
    } catch (_) {
      put(cur.copyWith(loadingMore: false, end: true));
    }
  }

  Future<bool> toggle(SavedItem item) async {
    final id = item.sId;
    if (id == null) return false;
    final wasRemoved = state.removed.contains(id);
    emit(state.copyWith(removed: wasRemoved ? ({...state.removed}..remove(id)) : {...state.removed, id}));
    try {
      await _files.setBookmark(id, on: wasRemoved, type: item.isFolder ? 'f' : 'p');
      return true;
    } catch (_) {
      emit(state.copyWith(removed: wasRemoved ? {...state.removed, id} : ({...state.removed}..remove(id))));
      return false;
    }
  }
}
