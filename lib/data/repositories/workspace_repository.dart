import '../../core/network/shura_api.dart';
import '../../core/storage/local_store.dart';
import '../models/workspace.dart';

class WorkspaceRepository {
  WorkspaceRepository(this.api, this.store);
  final ShuraApi api;
  final LocalStore store;

  Future<WorkspaceList> all() async {
    try {
      final res = await api.get(ShuraApi.workspaces, {'user_id': store.userId ?? ''}, withWorkspace: false);
      await store.writeJson('shura.workspaces', res);
      return WorkspaceList.fromJson(res);
    } catch (_) {
      final copy = store.readJson('shura.workspaces');
      if (copy != null) return WorkspaceList.fromJson(copy);
      rethrow;
    }
  }

  Future<void> select(String workspaceId) => store.write(LocalStore.kWorkspace, workspaceId);
}
