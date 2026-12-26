import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shura_mock_server/shura_mock_server.dart';
import 'package:test/test.dart';

void main() {
  late Handler h;
  late String token;
  const base = 'http://localhost$basePath';

  Future<Map<String, dynamic>> get(String path, [Map<String, String> q = const {}]) async {
    final res = await h(Request('GET', Uri.parse('$base$path').replace(queryParameters: q), headers: {'authorization': 'Bearer $token'}));
    return jsonDecode(await res.readAsString()) as Map<String, dynamic>;
  }

  setUp(() async {
    h = buildHandler();
    final res = await h(Request('POST', Uri.parse('$base/api/login'), body: jsonEncode({'email': demoEmail, 'password': demoPassword})));
    final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
    token = body['userData']['token'] as String;
  });

  test('wrong password is refused like the real server (msg error)', () async {
    final res = await h(Request('POST', Uri.parse('$base/api/login'), body: jsonEncode({'email': demoEmail, 'password': 'nope'})));
    expect(jsonDecode(await res.readAsString())['msg'], 'error');
  });

  test('tree, page, discussions and replies have the app shapes', () async {
    final root = await get('/shura_api/get_tree', {'wsId': 'w1', 'folderId': ''});
    expect(root['msg'], 'ok');
    expect((root['results']['folders'] as List).length, 5);
    final f1 = await get('/shura_api/get_tree', {'wsId': 'w1', 'folderId': 'f1'});
    expect((f1['results']['folderPath'] as List).single['name'], 'خطة 2027');
    final page = await get('/shura_api/get_page_data', {'pageId': 'p1'});
    expect(page['pageData']['type'], 'text');
    final disc = await get('/shura_api/get_page_discussions', {'pageId': 'p1', 'filter': 'All'});
    expect((disc['discussions'] as List).length, 2);
    final rep = await get('/shura_api/get_discussion_replies', {'discussionId': 'd1'});
    expect((rep['replies'] as List).length, 3);
  });

  test('reply, like and dashboard filters', () async {
    final add = await get('/shura_api/add_reply', {'discussionId': 'd1', 'text': 'hello'});
    expect(add['newReply']['content'], 'hello');
    await get('/shura_api/like', {'id': 'd1', 'type': 'comment'});
    final dash = await get('/shura_api/get_activity_discussions', {'wsId': 'w1', 'filter': 'Mentions', 'skip': '0'});
    expect((dash['discussions'] as List).isNotEmpty, true);
    expect(dash['discussions'][0]['activity']['page']['_id'], isNotNull);
  });

  test('no token gets msg error', () async {
    final res = await h(Request('GET', Uri.parse('$base/shura_api/get_tree')));
    expect(jsonDecode(await res.readAsString())['msg'], 'error');
  });
}
