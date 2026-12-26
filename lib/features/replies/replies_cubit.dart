import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/paged.dart';

class RepliesCubit extends Cubit<Paged<Reply>> {
  RepliesCubit(this._repo, this.discussion, {this.pageId}) : super(const Paged());
  final DiscussionRepository _repo;
  final Discussion discussion;
  final String? pageId;

  /// The id the old app sent when a file is a new reply.
  static const newReplyId = 'new Replay';

  Future<void> load() async {
    emit(state.copyWith(loading: state.items.isEmpty, clearFailure: true));
    try {
      final items = await _repo.replies(discussion.sId ?? '');
      emit(Paged(items: items, loading: false, end: true));
    } catch (e) {
      emit(state.copyWith(loading: false, failure: asFailure(e)));
    }
  }

  Future<bool> send(String text) async {
    try {
      final r = await _repo.reply(discussion.sId ?? '', text);
      emit(state.copyWith(items: [...state.items, r]));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> attach(String path) async {
    try {
      await _repo.upload(
        pageId: pageId ?? discussion.pageId ?? '',
        discussionId: discussion.sId ?? '',
        replyId: newReplyId,
        filePath: path,
      );
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> like(Reply r) async {
    final before = state.items;
    emit(state.copyWith(items: [
      for (final x in state.items)
        x.id == r.id ? x.copyWith(likedByMe: !x.likedByMe, likeCount: x.likeCount + (x.likedByMe ? -1 : 1)) : x,
    ]));
    try {
      await _repo.like(r.id ?? '', type: 'Reply');
      return true;
    } catch (_) {
      emit(state.copyWith(items: before));
      return false;
    }
  }
}
