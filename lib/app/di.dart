import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../core/network/shura_api.dart';
import '../core/storage/local_store.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/discussion_repository.dart';
import '../data/repositories/files_repository.dart';
import '../data/repositories/workspace_repository.dart';
import 'deep_links.dart';

final sl = GetIt.instance;

/// Registers everything. Tests pass their own [store] and [client] (the
/// client can forward into the mock server in-process).
Future<void> setupDependencies({LocalStore? store, http.Client? client}) async {
  await sl.reset();
  final s = store ?? await LocalStore.open();
  sl
    ..registerSingleton<LocalStore>(s)
    ..registerSingleton<ShuraApi>(ShuraApi(
      store: s,
      client: client,
      baseUrl: () => s.read(LocalStore.kServer) ?? AppConfig.defaultServer,
    ))
    ..registerLazySingleton(() => AuthRepository(sl(), sl()))
    ..registerLazySingleton(() => WorkspaceRepository(sl(), sl()))
    ..registerLazySingleton(() => FilesRepository(sl(), sl()))
    ..registerLazySingleton(() => DiscussionRepository(sl(), sl()))
    ..registerLazySingleton(() => ActivityRepository(sl(), sl()))
    ..registerSingleton(DeepLinks());
}
