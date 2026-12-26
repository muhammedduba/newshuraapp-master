import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_failure.dart';
import '../../data/models/page.dart';
import '../../data/repositories/files_repository.dart';
import '../common/paged.dart';

class PageViewerState {
  const PageViewerState({this.page, this.info, this.loading = true, this.failure, this.bookmarked = false});
  final PageData? page;
  final PageInfo? info;
  final bool loading;
  final ApiFailure? failure;
  final bool bookmarked;

  PageViewerState copyWith({PageData? page, PageInfo? info, bool? loading, ApiFailure? failure, bool clearFailure = false, bool? bookmarked}) =>
      PageViewerState(
        page: page ?? this.page,
        info: info ?? this.info,
        loading: loading ?? this.loading,
        failure: clearFailure ? null : failure ?? this.failure,
        bookmarked: bookmarked ?? this.bookmarked,
      );
}

class PageViewerCubit extends Cubit<PageViewerState> {
  PageViewerCubit(this._repo, this.pageId) : super(const PageViewerState());
  final FilesRepository _repo;
  final String pageId;

  Future<void> load() async {
    emit(state.copyWith(loading: state.page == null, clearFailure: true));
    try {
      final page = await _repo.page(pageId);
      emit(state.copyWith(page: page, loading: false, bookmarked: page.isBookmark));
    } catch (e) {
      emit(state.copyWith(loading: false, failure: asFailure(e)));
      return;
    }
    try {
      emit(state.copyWith(info: await _repo.info(pageId)));
    } catch (_) {}
  }

  /// Returns false when the server refused, after putting the old value back.
  Future<bool> toggleBookmark() async {
    final next = !state.bookmarked;
    emit(state.copyWith(bookmarked: next));
    try {
      await _repo.setBookmark(pageId, on: next);
      return true;
    } catch (_) {
      emit(state.copyWith(bookmarked: !next));
      return false;
    }
  }
}
