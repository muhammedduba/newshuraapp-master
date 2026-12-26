import '../../core/network/shura_api.dart';
import '../../core/storage/local_store.dart';
import '../models/activity.dart';
import '../models/json_read.dart';
import 'cached.dart';

class ActivityRepository {
  ActivityRepository(this.api, this.store);
  final ShuraApi api;
  final LocalStore store;

  /// The old app always asked with this folder id (its TODO said so too).
  static const rootFolder = '5a5b58ffae7e8e3e103edd03';

  Future<List<ActivityGroup>> activities({String folderId = rootFolder, int skip = 0}) => withCache(
        store,
        'act.$skip',
        () async => (await api.get(ShuraApi.activities, {'folderId': folderId, 'skip': skip}))['results'],
        (p) => jList(p, ActivityGroup.fromJson),
      );

  Future<List<SavedItem>> bookmarks({int skip = 0}) => withCache(
        store,
        'bm.$skip',
        () async => (await api.get(ShuraApi.bookmarks, {'skip': skip}))['results'],
        (p) => jList(p, SavedItem.fromJson),
      );

  Future<List<SavedItem>> recent({int skip = 0}) => withCache(
        store,
        'recent.$skip',
        () async => (await api.get(ShuraApi.history, {'skip': skip}))['results'],
        (p) => jList(p, SavedItem.fromJson),
      );
}
