import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../storage/local_store.dart';
import 'api_failure.dart';

/// Every request the app makes to the Shura server. Paths, parameters and
/// methods are the same as the original app, so the real server and the mock
/// server both answer it unchanged.
class ShuraApi {
  ShuraApi({required this.store, required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  final LocalStore store;
  final String Function() baseUrl;
  final http.Client _client;

  static const login = '/api/login';
  static const contactUs = '/api/contact_us';
  static const workspaces = '/api/get_workspaces';
  static const saveProfile = '/shura_api/save_user_profile';
  static const tree = '/shura_api/get_tree';
  static const treeSearch = '/shura_api/search_in_paf_names';
  static const pageData = '/shura_api/get_page_data';
  static const pageInfo = '/shura_api/get_page_info';
  static const pageDiscussions = '/shura_api/get_page_discussions';
  static const discussionReplies = '/shura_api/get_discussion_replies';
  static const addReply = '/shura_api/add_reply';
  static const addDiscussion = '/shura_api/add_discussion';
  static const like = '/shura_api/like';
  static const moveDiscussion = '/shura_api/move_discussion';
  static const discussionState = '/shura_api/set_discussion_state';
  static const addBookmark = '/shura_api/add_bookmark';
  static const removeBookmark = '/shura_api/remove_bookmark';
  static const activities = '/shura_api/get_new_activities';
  static const bookmarks = '/shura_api/get_user_bookmark';
  static const history = '/shura_api/get_user_history';
  static const uploadAttachment = '/shura_api/upload_attachment_for_page';
  static const dashboard = '/shura_api/get_activity_discussions';

  static const _timeout = Duration(seconds: 25);

  Uri _uri(String path, [Map<String, Object?>? query]) {
    final base = Uri.parse(baseUrl().trim().replaceAll(RegExp(r'/+$'), '') + path);
    if (query == null) return base;
    return base.replace(queryParameters: {
      for (final e in query.entries) e.key: e.value?.toString() ?? '',
    });
  }

  Map<String, String> get _auth => {'Authorization': 'Bearer ${store.token ?? ''}'};

  Map<String, Object?> _ws(Map<String, Object?> q) => {'wsId': store.workspaceId ?? '', ...q};

  /// GET with the bearer token; returns the decoded body when msg == ok.
  Future<Map<String, dynamic>> get(String path, Map<String, Object?> query, {bool withWorkspace = true}) {
    return _run(() => _client.get(_uri(path, withWorkspace ? _ws(query) : query), headers: _auth));
  }

  Future<Map<String, dynamic>> postJson(String path, Map<String, Object?> body) {
    return _run(() => _client.post(_uri(path), body: jsonEncode(body)));
  }

  Future<Map<String, dynamic>> multipart(String path, Map<String, String> fields, {String? filePath}) {
    return _run(() async {
      final req = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_auth)
        ..fields.addAll(fields);
      if (filePath != null && filePath.isNotEmpty) {
        req.files.add(await http.MultipartFile.fromPath('file', filePath,
            contentType: MediaType('application', 'x-tar')));
      }
      return http.Response.fromStream(await _client.send(req));
    });
  }

  Future<Map<String, dynamic>> _run(Future<http.Response> Function() call) async {
    http.Response res;
    try {
      res = await call().timeout(_timeout);
    } on SocketException catch (e) {
      throw ApiFailure(FailureKind.offline, e.message);
    } on TimeoutException {
      throw const ApiFailure(FailureKind.offline, 'timeout');
    } on http.ClientException catch (e) {
      throw ApiFailure(FailureKind.offline, e.message);
    }
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw ApiFailure(FailureKind.server, 'HTTP ${res.statusCode}');
    }
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw const ApiFailure(FailureKind.server, 'not json');
    }
    if (decoded is! Map<String, dynamic>) throw const ApiFailure(FailureKind.server, 'bad shape');
    if (decoded['msg'] != 'ok') throw ApiFailure(FailureKind.refused, decoded['msg']?.toString());
    return decoded;
  }
}
