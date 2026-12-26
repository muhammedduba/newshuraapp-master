import '../../core/network/shura_api.dart';
import '../../core/storage/local_store.dart';
import '../models/discussion.dart';
import '../models/json_read.dart';
import 'cached.dart';

/// Filters the dashboard asks the server for, exactly as the old app sent them.
enum DashboardFilter {
  newDiscussions('New Discussions', 'new_discussions'),
  openDiscussions('Open Discussions', 'open_discussions'),
  mentions('Mentions', 'mentions');

  const DashboardFilter(this.wire, this.labelKey);
  final String wire;
  final String labelKey;
}

class DiscussionRepository {
  DiscussionRepository(this.api, this.store);
  final ShuraApi api;
  final LocalStore store;

  static const pageSize = 10;

  Future<List<Discussion>> dashboard(DashboardFilter filter, {int skip = 0}) => withCache(
        store,
        'dash.${filter.name}.$skip',
        () async => (await api.get(ShuraApi.dashboard, {'filter': filter.wire, 'skip': skip}))['discussions'],
        (p) => jList(p, Discussion.fromJson),
      );

  Future<List<Discussion>> forPage(String pageId, {String filter = 'All'}) => withCache(
        store,
        'disc.$pageId',
        () async => (await api.get(ShuraApi.pageDiscussions, {'pageId': pageId, 'filter': filter}))['discussions'],
        (p) => jList(p, Discussion.fromJson).where((d) => !d.isArchived).toList(),
      );

  Future<List<Reply>> replies(String discussionId) => withCache(
        store,
        'replies.$discussionId',
        () async => (await api.get(ShuraApi.discussionReplies, {'discussionId': discussionId}))['replies'],
        (p) => jList(p, Reply.fromJson),
      );

  Future<Discussion> add(String pageId, String text) async {
    final res = await api.get(ShuraApi.addDiscussion, {'pageId': pageId, 'text': text});
    return Discussion.fromJson(jMap(res['results']) ?? const {});
  }

  Future<Reply> reply(String discussionId, String text) async {
    final res = await api.get(ShuraApi.addReply, {'discussionId': discussionId, 'text': text});
    return Reply.fromJson(jMap(res['newReply']) ?? const {});
  }

  /// [type] is "comment" for a discussion and "Reply" for a reply (as before).
  Future<void> like(String id, {required String type}) => api.get(ShuraApi.like, {'id': id, 'type': type});

  Future<void> setState(String id, int state) => api.get(ShuraApi.discussionState, {'id': id, 'state': state});

  Future<void> move(String discussionId, String toPageId) =>
      api.get(ShuraApi.moveDiscussion, {'pageId': toPageId, 'discussionId': discussionId}, withWorkspace: false);

  /// Sends a file as a new discussion (replyId empty) or as a reply.
  Future<String?> upload({required String pageId, required String discussionId, String replyId = '', required String filePath}) async {
    final res = await api.multipart(
      ShuraApi.uploadAttachment,
      {
        'userId': store.userId ?? '',
        'wsId': store.workspaceId ?? '',
        'pageId': pageId,
        'discussionId': discussionId,
        'replayId': replyId,
      },
      filePath: filePath,
    );
    return res['link']?.toString();
  }
}
