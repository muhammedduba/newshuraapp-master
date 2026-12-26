import '../../core/network/api_failure.dart';
import '../../core/network/shura_api.dart';
import '../../core/storage/local_store.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this.api, this.store);
  final ShuraApi api;
  final LocalStore store;

  ShuraUser? currentUser() {
    final j = store.readJson(LocalStore.kUser);
    if (j == null || store.token == null) return null;
    return ShuraUser.fromJson(j);
  }

  Future<ShuraUser> login(String email, String password) async {
    try {
      final res = await api.postJson(ShuraApi.login, {'email': email, 'password': password});
      final data = res['userData'];
      if (data is! Map<String, dynamic>) throw const ApiFailure(FailureKind.server, 'no userData');
      final user = ShuraUser.fromJson(data);
      await store.write(LocalStore.kToken, user.token);
      await store.write(LocalStore.kWorkspace, user.wsId);
      await store.write(LocalStore.kUserId, user.userId);
      await store.writeJson(LocalStore.kUser, user.toJson());
      return user;
    } on ApiFailure catch (f) {
      if (f.kind == FailureKind.refused) throw const ApiFailure(FailureKind.credentials);
      rethrow;
    }
  }

  Future<void> logout() => store.clearSession();

  Future<void> saveUser(ShuraUser user) => store.writeJson(LocalStore.kUser, user.toJson());

  /// Saves name (and photo when [imagePath] is given). Returns the user as
  /// the server now has it.
  Future<ShuraUser> updateProfile(ShuraUser user, {required String name, String? imagePath}) async {
    final res = await api.multipart(
      ShuraApi.saveProfile,
      {'userId': store.userId ?? user.userId ?? '', 'wsId': store.workspaceId ?? '', 'name': name},
      filePath: imagePath,
    );
    final img = res['img']?.toString();
    final updated = user.copyWith(name: name, image: (img == null || img.isEmpty) ? null : img);
    await saveUser(updated);
    return updated;
  }

  Future<void> sendFeedback({required String name, required String email, required String message}) async {
    await api.get(ShuraApi.contactUs, {'name': name, 'email': email, 'message': message}, withWorkspace: false);
  }
}
