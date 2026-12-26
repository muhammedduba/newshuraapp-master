import 'package:flutter_test/flutter_test.dart';
import 'package:shura_app_v1/app/deep_links.dart';
import 'package:shura_app_v1/core/utils/file_kind.dart';
import 'package:shura_app_v1/core/utils/shura_date.dart';
import 'package:shura_app_v1/data/models/discussion.dart';

void main() {
  final now = DateTime(2026, 12, 26, 12, 0);

  test('server date shapes parse', () {
    expect(parseShuraDate('10:42 PM', now: now), DateTime(2026, 12, 26, 22, 42));
    expect(parseShuraDate('Yesterday / 9:05 AM', now: now), DateTime(2026, 12, 25, 9, 5));
    expect(parseShuraDate('14/03 - 10:42 PM', now: now), DateTime(2026, 3, 14, 22, 42));
    expect(parseShuraDate('2024-03-14 / 10:42 PM', now: now), DateTime(2024, 3, 14, 22, 42));
    expect(parseShuraDate('', now: now), isNull);
  });

  test('dashboard discussion reads its page from activity', () {
    final d = Discussion.fromJson({
      '_id': 'd1',
      'state': 1,
      'likedByMe': 1,
      'likeCount': '3',
      'activity': {'page': {'_id': 'p1', 'name': 'Plan'}},
    });
    expect(d.pageId, 'p1');
    expect(d.pageName, 'Plan');
    expect(d.isLocked, isTrue);
    expect(d.likedByMe, isTrue);
    expect(d.likeCount, 3);
  });

  test('file kinds', () {
    expect(FileKind.of('text'), FileKind.shura);
    expect(FileKind.of('XLSX'), FileKind.excel);
    expect(FileKind.of('googleDrive'), FileKind.drive);
    expect(FileKind.of('f'), FileKind.folder);
  });

  test('shared links parse like the old app', () {
    final f = ShuraLink.parse(Uri.parse('https://shurasystem.com/v8/client/files?currentFolderId=abc'));
    expect(f, isA<FolderLink>());
    final p = ShuraLink.parse(Uri.parse('https://shurasystem.com/v8/client/editPage?pageId=p1&wsId=w2'));
    expect((p as PageLink).pageId, 'p1');
    expect(p.wsId, 'w2');
  });
}
