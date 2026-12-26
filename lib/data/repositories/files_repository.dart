import '../../core/network/api_failure.dart';
import '../../core/network/shura_api.dart';
import '../../core/storage/local_store.dart';
import '../models/json_read.dart';
import '../models/page.dart';
import '../models/tree.dart';
import 'cached.dart';

class FilesRepository {
  FilesRepository(this.api, this.store);
  final ShuraApi api;
  final LocalStore store;

  Future<Tree> tree(String folderId) => withCache(
        store,
        'tree.$folderId',
        () async => (await api.get(ShuraApi.tree, {'folderId': folderId}))['results'],
        (p) => Tree.fromJson(jMap(p)),
      );

  Future<Tree> search(String text) async {
    final res = await api.get(ShuraApi.treeSearch, {'text': text});
    return Tree.fromJson(jMap(res['results']));
  }

  Future<PageData> page(String pageId) => withCache(
        store,
        'page.$pageId',
        () async => (await api.get(ShuraApi.pageData, {'pageId': pageId}))['pageData'],
        (p) {
          final m = jMap(p);
          if (m == null) throw const ApiFailure(FailureKind.server, 'no pageData');
          return PageData.fromJson(m);
        },
      );

  Future<PageInfo> info(String pageId) => withCache(
        store,
        'info.$pageId',
        () => api.get(ShuraApi.pageInfo, {'pageId': pageId}),
        (p) => PageInfo.fromJson(jMap(p) ?? const {}),
      );

  /// [type] is "p" for pages and "f" for folders.
  Future<void> setBookmark(String id, {required bool on, String type = 'p'}) async {
    await api.get(on ? ShuraApi.addBookmark : ShuraApi.removeBookmark, {'_id': id, 'type': type});
  }
}
