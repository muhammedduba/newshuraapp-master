import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_failure.dart';
import '../../data/models/tree.dart';
import '../../data/repositories/files_repository.dart';
import '../common/paged.dart';

class FilesState {
  const FilesState({this.tree, this.loading = true, this.failure, this.query = '', this.results, this.searching = false});
  final Tree? tree;
  final bool loading;
  final ApiFailure? failure;
  final String query;
  final Tree? results;
  final bool searching;

  bool get inSearch => query.trim().isNotEmpty;

  FilesState copyWith({Tree? tree, bool? loading, ApiFailure? failure, bool clearFailure = false, String? query, Tree? results, bool clearResults = false, bool? searching}) =>
      FilesState(
        tree: tree ?? this.tree,
        loading: loading ?? this.loading,
        failure: clearFailure ? null : failure ?? this.failure,
        query: query ?? this.query,
        results: clearResults ? null : results ?? this.results,
        searching: searching ?? this.searching,
      );
}

class FilesCubit extends Cubit<FilesState> {
  FilesCubit(this._repo, this.folderId) : super(const FilesState());
  final FilesRepository _repo;
  final String folderId;
  Timer? _debounce;
  int _searchSeq = 0;

  Future<void> load() async {
    emit(state.copyWith(loading: state.tree == null, clearFailure: true));
    try {
      final t = await _repo.tree(folderId);
      emit(state.copyWith(tree: t, loading: false));
    } catch (e) {
      emit(state.copyWith(loading: false, failure: asFailure(e)));
    }
  }

  void search(String q) {
    _debounce?.cancel();
    emit(state.copyWith(query: q, searching: q.trim().isNotEmpty, clearResults: q.trim().isEmpty));
    if (q.trim().isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 380), () async {
      final seq = ++_searchSeq;
      try {
        final r = await _repo.search(q.trim());
        if (seq == _searchSeq && !isClosed) emit(state.copyWith(results: r, searching: false));
      } catch (e) {
        if (seq == _searchSeq && !isClosed) emit(state.copyWith(results: const Tree(), searching: false));
      }
    });
  }

  void toggleBookmark(PageItem page) {
    final t = state.tree;
    if (t == null) return;
    emit(state.copyWith(
      tree: Tree(
        folders: t.folders,
        folderPath: t.folderPath,
        pages: [
          for (final p in t.pages)
            p.sId == page.sId
                ? PageItem(sId: p.sId, name: p.name, type: p.type, downloadUrl: p.downloadUrl, isBookmark: !p.isBookmark)
                : p,
        ],
      ),
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
