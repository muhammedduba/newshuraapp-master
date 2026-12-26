import 'package:flutter_test/flutter_test.dart';
import 'package:shura_app_v1/app/di.dart';
import 'package:shura_app_v1/core/network/api_failure.dart';
import 'package:shura_app_v1/data/repositories/activity_repository.dart';
import 'package:shura_app_v1/data/repositories/auth_repository.dart';
import 'package:shura_app_v1/data/repositories/discussion_repository.dart';
import 'package:shura_app_v1/data/repositories/files_repository.dart';
import 'package:shura_app_v1/data/repositories/workspace_repository.dart';
import 'package:shura_mock_server/shura_mock_server.dart';

import 'support/harness.dart';

/// The app's real data layer against the mock server (in-process).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => bootApp(lang: 'en'));

  test('wrong password becomes a credentials failure', () async {
    expect(
      () => sl<AuthRepository>().login(demoEmail, 'wrong-pass'),
      throwsA(isA<ApiFailure>().having((f) => f.kind, 'kind', FailureKind.credentials)),
    );
  });

  test('sign in, browse, discuss, reply, bookmark', () async {
    final user = await sl<AuthRepository>().login(demoEmail, demoPassword);
    expect(user.name, 'Mohammad Douba');
    expect(sl<AuthRepository>().currentUser()?.token, isNotEmpty);

    final ws = await sl<WorkspaceRepository>().all();
    expect(ws.workspaces.length, 3);

    final root = await sl<FilesRepository>().tree('');
    expect(root.folders.length, 5);
    final plan = await sl<FilesRepository>().tree('f1');
    expect(plan.pages.map((p) => p.sId), contains('p1'));

    final page = await sl<FilesRepository>().page('p1');
    expect(page.isText, isTrue);
    expect(page.fullPath.last.name, 'خطة 2027');
    final info = await sl<FilesRepository>().info('p1');
    expect(info.discussions, 2);

    final discussions = sl<DiscussionRepository>();
    final list = await discussions.forPage('p1');
    expect(list.length, 2);
    final added = await discussions.add('p1', 'New idea');
    expect(added.content, 'New idea');
    final reply = await discussions.reply('d1', 'Agreed');
    expect(reply.content, 'Agreed');
    expect((await discussions.replies('d1')).length, 4);
    await discussions.like('d1', type: 'comment');
    final mentions = await discussions.dashboard(DashboardFilter.mentions);
    expect(mentions, isNotEmpty);
    expect(mentions.first.pageName, isNotNull);

    await sl<FilesRepository>().setBookmark('p2', on: true);
    final marks = await sl<ActivityRepository>().bookmarks();
    expect(marks.map((m) => m.sId), contains('p2'));
    final groups = await sl<ActivityRepository>().activities();
    expect(groups, isNotEmpty);
  });
}
