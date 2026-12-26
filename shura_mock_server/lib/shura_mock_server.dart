/// A stand-in for the Shura server: same routes, same JSON shapes, demo data.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:mime/mime.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'src/dates.dart';
import 'src/db.dart';

export 'src/db.dart' show MockDb;
export 'src/seed.dart' show demoEmail, demoPassword;

const basePath = '/v8/server/web/index.php';

/// Builds the request handler. [publicUrl] is how phones reach this server
/// (used for links to uploaded and sample files).
Handler buildHandler({MockDb? db, String publicUrl = 'http://localhost:8080'}) {
  final api = _Api(db ?? MockDb(), publicUrl);
  final r = Router();
  void get(String path, Response Function(Request, MUser) f) {
    r.get('$basePath$path', (Request q) => api.authed(q, f));
  }

  r.post('$basePath/api/login', api.login);
  get('/api/contact_us', (q, u) => _ok({}));
  get('/api/get_workspaces', api.workspaces);
  r.post('$basePath/shura_api/save_user_profile', (Request q) => api.saveProfile(q));
  get('/shura_api/get_tree', api.tree);
  get('/shura_api/search_in_paf_names', api.search);
  get('/shura_api/get_page_data', api.pageData);
  get('/shura_api/get_page_info', api.pageInfo);
  get('/shura_api/get_page_discussions', api.pageDiscussions);
  get('/shura_api/get_discussion_replies', api.replies);
  get('/shura_api/add_reply', api.addReply);
  get('/shura_api/add_discussion', api.addDiscussion);
  get('/shura_api/like', api.like);
  get('/shura_api/move_discussion', api.move);
  get('/shura_api/set_discussion_state', api.setState);
  get('/shura_api/add_bookmark', (q, u) => api.bookmark(q, u, true));
  get('/shura_api/remove_bookmark', (q, u) => api.bookmark(q, u, false));
  get('/shura_api/get_new_activities', api.activities);
  get('/shura_api/get_user_bookmark', api.bookmarks);
  get('/shura_api/get_user_history', api.history);
  r.post('$basePath/shura_api/upload_attachment_for_page', (Request q) => api.upload(q));
  get('/shura_api/get_activity_discussions', api.dashboard);
  r.get('/media/<id>/<name>', api.media);
  r.get('/', (Request q) => Response.ok('Shura mock server. API under $basePath\nDemo login: mohammad@shura.demo / Shura@2026\n'));

  return const Pipeline().addMiddleware(_cors()).addHandler(r.call);
}

Response _ok(Map<String, Object?> body) =>
    Response.ok(jsonEncode({'msg': 'ok', ...body}), headers: {'content-type': 'application/json; charset=utf-8'});
Response _error([String why = 'error']) =>
    Response.ok(jsonEncode({'msg': 'error', 'error': why}), headers: {'content-type': 'application/json; charset=utf-8'});

Middleware _cors() => (inner) => (req) async {
      const h = {
        'access-control-allow-origin': '*',
        'access-control-allow-headers': 'Authorization, Content-Type',
        'access-control-allow-methods': 'GET, POST, OPTIONS',
      };
      if (req.method == 'OPTIONS') return Response.ok('', headers: h);
      final res = await inner(req);
      return res.change(headers: h);
    };

class _Api {
  _Api(this.db, this.publicUrl);
  final MockDb db;
  final String publicUrl;

  static const pageSize = 10;
  static const listSize = 20;

  MUser? _user(Request q) {
    final auth = q.headers['authorization'] ?? '';
    final token = auth.startsWith('Bearer ') ? auth.substring(7).trim() : '';
    final id = db.tokens[token];
    return id == null ? null : db.users[id];
  }

  Response authed(Request q, Response Function(Request, MUser) f) {
    final u = _user(q);
    if (u == null) return _error('not authorized');
    final ws = q.url.queryParameters['wsId'];
    if (ws != null && ws.isNotEmpty && db.workspaces.containsKey(ws)) db.selectedWs[u.id] = ws;
    return f(q, u);
  }

  String _ws(Request q, MUser u) {
    final ws = q.url.queryParameters['wsId'];
    return (ws != null && db.workspaces.containsKey(ws)) ? ws : (db.selectedWs[u.id] ?? 'w1');
  }

  String _date(DateTime d) => shuraDate(d, now: DateTime.now().isAfter(db.now) ? DateTime.now() : db.now);

  // ------------------------------------------------------------------ auth
  Future<Response> login(Request q) async {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(await q.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return _error('bad body');
    }
    final email = (body['email'] ?? '').toString().trim().toLowerCase();
    final pass = (body['password'] ?? '').toString();
    final u = db.users.values.where((x) => x.email == email && x.password == pass).firstOrNull;
    if (u == null) return _error('Email or password incorrect');
    final token = 'demo-${u.id}-${DateTime.now().microsecondsSinceEpoch}';
    db.tokens[token] = u.id;
    return _ok({
      'userData': {'_id': u.id, 'name': u.name, 'email': u.email, 'token': token, 'img': u.img, 'wsId': db.selectedWs[u.id] ?? 'w1'},
    });
  }

  Response workspaces(Request q, MUser u) {
    final mine = db.workspaces.values.where((w) => w.members.contains(u.id));
    return _ok({
      'hisWorkspaces': [
        for (final w in mine)
          {
            '_id': w.id,
            'name': w.name,
            'img': '',
            'placeName': w.place,
            'memberCount': w.members.length,
            'newMessage': db.discussions.values.where((d) => d.ws == w.id && d.unreadFor.contains(u.id)).length,
            'newMention': db.discussions.values.where((d) => d.ws == w.id && d.unreadFor.contains(u.id) && db.mentions(d.content, u)).length,
          },
      ],
      'selectedWs': db.selectedWs[u.id],
    });
  }

  Future<Response> saveProfile(Request q) async {
    final u = _user(q);
    if (u == null) return _error('not authorized');
    final form = await _multipart(q);
    final name = form.fields['name']?.trim();
    if (name != null && name.isNotEmpty) u.name = name;
    String img = '';
    final file = form.file;
    if (file != null) {
      final id = db.newId('img');
      _files[id] = (form.fileName ?? 'photo.jpg', file);
      img = '$publicUrl/media/$id/${Uri.encodeComponent(form.fileName ?? 'photo.jpg')}';
      u.img = img;
    }
    return _ok({'img': img});
  }

  // ----------------------------------------------------------------- files
  bool _bookmarked(MUser u, String id) => db.bookmarks[u.id]?.containsKey(id) ?? false;

  Map<String, Object?> _pageItem(MPage p, MUser u) => {
        '_id': p.id,
        'name': p.name,
        'type': p.type,
        'downloadUrl': p.type == 'text' ? '' : '$publicUrl/media/${p.id}/${Uri.encodeComponent(p.name)}',
        'isBookmark': _bookmarked(u, p.id),
      };

  List<Map<String, Object?>> _path(String? folderId) {
    final out = <Map<String, Object?>>[];
    var f = folderId == null ? null : db.folders[folderId];
    while (f != null) {
      out.insert(0, {'_id': f.id, 'name': f.name});
      f = f.parent == null ? null : db.folders[f.parent];
    }
    return out;
  }

  Response tree(Request q, MUser u) {
    final ws = _ws(q, u);
    final raw = q.url.queryParameters['folderId'] ?? '';
    final folderId = raw.isEmpty || raw == 'null' ? null : raw;
    if (folderId != null) {
      db.history.removeWhere((h) => h.user == u.id && h.itemId == folderId);
      db.history.add(MHistory(u.id, ws, folderId, true, DateTime.now()));
    }
    final folders = db.folders.values.where((f) => f.ws == ws && f.parent == folderId).toList()..sort((a, b) => a.name.compareTo(b.name));
    final pages = db.pages.values.where((p) => p.ws == ws && folderId != null && p.folder == folderId).toList()
      ..sort((a, b) => b.edited.compareTo(a.edited));
    return _ok({
      'results': {
        'folders': [for (final f in folders) {'_id': f.id, 'name': f.name, 'isPrivte': f.private}],
        'folderPath': _path(folderId),
        'pages': [for (final p in pages) _pageItem(p, u)],
      },
    });
  }

  Response search(Request q, MUser u) {
    final ws = _ws(q, u);
    final text = (q.url.queryParameters['text'] ?? '').trim().toLowerCase();
    if (text.isEmpty) return _ok({'results': {'folders': [], 'folderPath': [], 'pages': []}});
    return _ok({
      'results': {
        'folders': [
          for (final f in db.folders.values.where((f) => f.ws == ws && f.name.toLowerCase().contains(text)))
            {'_id': f.id, 'name': f.name, 'isPrivte': f.private},
        ],
        'folderPath': [],
        'pages': [for (final p in db.pages.values.where((p) => p.ws == ws && p.name.toLowerCase().contains(text))) _pageItem(p, u)],
      },
    });
  }

  Response pageData(Request q, MUser u) {
    final p = db.pages[q.url.queryParameters['pageId']];
    if (p == null) return _error('no page');
    p.views++;
    db.history.removeWhere((h) => h.user == u.id && h.itemId == p.id);
    db.history.add(MHistory(u.id, p.ws, p.id, false, DateTime.now()));
    final editor = db.users[p.editor]!;
    return _ok({
      'pageData': {
        '_id': p.id,
        'name': p.name,
        'permission': 'edit',
        'updatesCount': db.discussions.values.where((d) => d.page == p.id && d.unreadFor.contains(u.id)).length,
        'isBookmark': _bookmarked(u, p.id),
        'creator': db.users[p.creator]!.name,
        'createDate': _date(p.created),
        'text': p.text,
        'type': p.type,
        'folderFather': p.folder,
        'fullPath': _path(p.folder),
        'lastEdit': {'member': editor.member(), 'date': _date(p.edited)},
        'editUrl': 'https://shurasystem.com/v8/client/editPage?pageId=${p.id}&wsId=${p.ws}',
        'downloadUrl': p.type == 'text' ? '' : '$publicUrl/media/${p.id}/${Uri.encodeComponent(p.name)}',
        'directUrl': p.type == 'text' || p.type == 'googleDrive' ? '' : '$publicUrl/media/${p.id}/${Uri.encodeComponent(p.name)}',
      },
    });
  }

  Response pageInfo(Request q, MUser u) {
    final p = db.pages[q.url.queryParameters['pageId']];
    if (p == null) return _error('no page');
    final ds = db.discussions.values.where((d) => d.page == p.id && d.state != 4).toList();
    final rs = [for (final d in ds) ...db.repliesOf(d.id)];
    final people = {p.creator, p.editor, for (final d in ds) d.writer, for (final r in rs) r.writer};
    final words = p.text.replaceAll(RegExp(r'<[^>]+>'), ' ').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    return _ok({
      'views': p.views,
      'creator': db.users[p.creator]!.member(),
      'creationDate': _date(p.created),
      'wordCount': words,
      'edits': p.edits,
      'discussions': ds.length,
      'replies': rs.length,
      'locked': p.locked,
      'archived': false,
      'attachments': ds.where((d) => d.type != 'text').length,
      'participants': [for (final id in people) db.users[id]!.member()],
    });
  }

  // ----------------------------------------------------------- discussions
  Map<String, Object?> _reply(MReply r, MUser u) => {
        'id': r.id,
        'writerImg': db.users[r.writer]!.img,
        'writer': db.users[r.writer]!.name,
        'date': _date(r.created),
        'memberId': r.writer,
        'likeCount': r.likes.length,
        'disLikeCount': 0,
        'likedByMe': r.likes.contains(u.id) ? 1 : 0,
        'content': r.content,
        'type': r.type,
        'url': r.url == null ? null : '$publicUrl${r.url}',
        'fileName': r.fileName,
        'size': r.size,
      };

  Map<String, Object?> _discussion(MDiscussion d, MUser u, {bool withPage = false}) {
    final rs = db.repliesOf(d.id);
    final writers = <String>[];
    for (final r in rs.reversed) {
      if (!writers.contains(r.writer)) writers.add(r.writer);
    }
    final page = db.pages[d.page];
    final unread = d.unreadFor.contains(u.id);
    return {
      '_id': d.id,
      'writer': db.users[d.writer]!.name,
      'writerImg': db.users[d.writer]!.img,
      'content': d.content,
      'last_open_date': _date(db.lastActivity(d)),
      'commenter_id': d.writer,
      'state': d.state,
      'wsId': d.ws,
      'likeCount': d.likes.length,
      'disLikeCount': 0,
      'newEvent': unread ? 1 : 0,
      'likedByMe': d.likes.contains(u.id) ? 1 : 0,
      'newReplies': unread && withPage ? [for (final r in rs.reversed.take(2).toList().reversed) _reply(r, u)] : [],
      'repliesCount': rs.length,
      'lastReply': rs.isEmpty ? '' : rs.last.content,
      'replysOverview': [
        for (final w in writers.take(4)) {'writer': db.users[w]!.name, 'writerImg': db.users[w]!.img},
      ],
      'type': d.type,
      'url': d.url == null ? null : '$publicUrl${d.url}',
      'fileName': d.fileName,
      'size': d.size,
      'unread': unread ? 1 : 0,
      if (withPage && page != null) 'activity': {'page': {'_id': page.id, 'name': page.name}},
    };
  }

  Response pageDiscussions(Request q, MUser u) {
    final pageId = q.url.queryParameters['pageId'];
    final list = db.discussions.values.where((d) => d.page == pageId && d.state != 4).toList()
      ..sort((a, b) => db.lastActivity(b).compareTo(db.lastActivity(a)));
    final out = [for (final d in list) _discussion(d, u)];
    var fresh = 0;
    for (final d in list) {
      if (d.unreadFor.remove(u.id)) fresh++;
    }
    return _ok({'discussions': out, 'newEvent': fresh});
  }

  Response replies(Request q, MUser u) {
    final d = db.discussions[q.url.queryParameters['discussionId']];
    if (d == null) return _error('no discussion');
    d.unreadFor.remove(u.id);
    return _ok({'replies': [for (final r in db.repliesOf(d.id)) _reply(r, u)]});
  }

  Response addReply(Request q, MUser u) {
    final d = db.discussions[q.url.queryParameters['discussionId']];
    final text = (q.url.queryParameters['text'] ?? '').trim();
    if (d == null || text.isEmpty) return _error('bad request');
    if (d.state != 0) return _error('locked');
    final r = MReply(db.newId('r'), d.id, u.id, text, DateTime.now());
    db.replies[r.id] = r;
    final ws = db.workspaces[d.ws];
    d.unreadFor.addAll((ws?.members ?? const []).where((m) => m != u.id));
    return _ok({'newReply': _reply(r, u)});
  }

  Response addDiscussion(Request q, MUser u) {
    final page = db.pages[q.url.queryParameters['pageId']];
    final text = (q.url.queryParameters['text'] ?? '').trim();
    if (page == null || text.isEmpty) return _error('bad request');
    final ws = db.workspaces[page.ws];
    final d = MDiscussion(db.newId('d'), page.ws, page.id, u.id, text, DateTime.now(),
        unread: {...(ws?.members ?? const <String>[]).where((m) => m != u.id)});
    db.discussions[d.id] = d;
    return _ok({'results': _discussion(d, u)});
  }

  Response like(Request q, MUser u) {
    final id = q.url.queryParameters['id'] ?? '';
    final likes = db.discussions[id]?.likes ?? db.replies[id]?.likes;
    if (likes == null) return _error('not found');
    if (!likes.remove(u.id)) likes.add(u.id);
    return _ok({});
  }

  Response move(Request q, MUser u) {
    final d = db.discussions[q.url.queryParameters['discussionId']];
    final page = db.pages[q.url.queryParameters['pageId']];
    if (d == null || page == null) return _error('not found');
    d.page = page.id;
    return _ok({});
  }

  Response setState(Request q, MUser u) {
    final d = db.discussions[q.url.queryParameters['id']];
    final s = int.tryParse(q.url.queryParameters['state'] ?? '');
    if (d == null || s == null) return _error('bad request');
    d.state = s;
    return _ok({});
  }

  Response dashboard(Request q, MUser u) {
    final ws = _ws(q, u);
    final filter = q.url.queryParameters['filter'] ?? 'New Discussions';
    final skip = int.tryParse(q.url.queryParameters['skip'] ?? '') ?? 0;
    Iterable<MDiscussion> list = db.discussions.values.where((d) => d.ws == ws && d.state != 4);
    switch (filter) {
      case 'Mentions':
        list = list.where((d) => db.mentions(d.content, u) || db.repliesOf(d.id).any((r) => db.mentions(r.content, u)));
      case 'Open Discussions':
        list = list.where((d) => d.state == 0);
      default:
        list = list.where((d) => d.unreadFor.contains(u.id));
    }
    final sorted = list.toList()..sort((a, b) => db.lastActivity(b).compareTo(db.lastActivity(a)));
    return _ok({'discussions': [for (final d in sorted.skip(skip).take(pageSize)) _discussion(d, u, withPage: true)]});
  }

  // ------------------------------------------------------- activity / saved
  Response activities(Request q, MUser u) {
    final ws = _ws(q, u);
    final skip = int.tryParse(q.url.queryParameters['skip'] ?? '') ?? 0;
    final groups = <MPage, List<(DateTime, Map<String, Object?>)>>{};
    void add(MPage p, DateTime at, String type, String by, String text, String cls) {
      groups.putIfAbsent(p, () => []).add((
        at,
        {
          '_id': db.newId('a'),
          'status': at.isAfter(db.ago(days: 1)) ? 0 : 1,
          'byUserId': by,
          'memberName': db.users[by]!.name,
          'pageName': p.name,
          'page_id': p.id,
          'date': _date(at),
          'activity_type': type,
          'icon': {'class': cls, 'icon': cls, 'eventText': text},
        }
      ));
    }

    final ar = ws != 'w2';
    String say(String who, String what) => '<b>$who</b> ${switch (what) {
          'edit' => ar ? 'عدّل الصفحة' : 'edited the page',
          'mention' => ar ? 'أشار إليك في نقاش' : 'mentioned you in a discussion',
          'start' => ar ? 'بدأ نقاشاً جديداً' : 'started a discussion',
          'mention_reply' => ar ? 'أشار إليك في رد' : 'mentioned you in a reply',
          _ => ar ? 'ردّ على نقاش' : 'replied to a discussion',
        }}';
    for (final p in db.pages.values.where((p) => p.ws == ws)) {
      if (p.edited.isAfter(db.ago(days: 14)) && p.editor != u.id) {
        add(p, p.edited, '15', p.editor, say(db.users[p.editor]!.name, 'edit'), 'edit');
      }
    }
    for (final d in db.discussions.values.where((d) => d.ws == ws)) {
      final page = db.pages[d.page];
      if (page == null || d.writer == u.id) continue;
      final mention = db.mentions(d.content, u);
      add(page, d.created, mention ? '-3' : '1', d.writer,
          say(db.users[d.writer]!.name, mention ? 'mention' : 'start'),
          mention ? 'mention' : 'discussion');
      for (final r in db.repliesOf(d.id).where((r) => r.writer != u.id)) {
        final m = db.mentions(r.content, u);
        add(page, r.created, m ? '-3' : '2', r.writer,
            say(db.users[r.writer]!.name, m ? 'mention_reply' : 'reply'),
            m ? 'mention' : 'reply');
      }
    }
    final ordered = groups.entries.toList()
      ..sort((a, b) => b.value.map((e) => e.$1).reduce((x, y) => x.isAfter(y) ? x : y).compareTo(a.value.map((e) => e.$1).reduce((x, y) => x.isAfter(y) ? x : y)));
    return _ok({
      'results': [
        for (final g in ordered.skip(skip).take(pageSize))
          {
            'name': g.key.name,
            '_id': g.key.id,
            'type': g.key.type,
            'data': [for (final e in (g.value..sort((a, b) => b.$1.compareTo(a.$1)))) e.$2],
            'yellowCount': g.value.where((e) => e.$2['activity_type'] == '15').length,
            'greenCount': g.value.where((e) => e.$2['activity_type'] == '1' || e.$2['activity_type'] == '2').length,
            'mentionsCount': g.value.where((e) => e.$2['activity_type'] == '-3').length,
          },
      ],
    });
  }

  Response bookmarks(Request q, MUser u) {
    final ws = _ws(q, u);
    final skip = int.tryParse(q.url.queryParameters['skip'] ?? '') ?? 0;
    final marks = db.bookmarks[u.id] ?? const {};
    final out = <Map<String, Object?>>[];
    marks.forEach((id, type) {
      final f = db.folders[id];
      final p = db.pages[id];
      if (f != null && f.ws == ws) out.add({'_id': id, 'name': f.name, 'type': 'f'});
      if (p != null && p.ws == ws) out.add({'_id': id, 'name': p.name, 'type': 'p'});
    });
    return _ok({'results': out.skip(skip).take(listSize).toList()});
  }

  Response history(Request q, MUser u) {
    final ws = _ws(q, u);
    final skip = int.tryParse(q.url.queryParameters['skip'] ?? '') ?? 0;
    final list = db.history.where((h) => h.user == u.id && h.ws == ws).toList()..sort((a, b) => b.at.compareTo(a.at));
    return _ok({
      'results': [
        for (final h in list.skip(skip).take(listSize))
          if (h.isFolder && db.folders[h.itemId] != null)
            {'_id': h.itemId, 'name': db.folders[h.itemId]!.name, 'type': '', 'date': _date(h.at)}
          else if (db.pages[h.itemId] != null)
            {'_id': h.itemId, 'name': db.pages[h.itemId]!.name, 'type': db.pages[h.itemId]!.type, 'date': _date(h.at)},
      ],
    });
  }

  Response bookmark(Request q, MUser u, bool on) {
    final id = q.url.queryParameters['_id'] ?? '';
    final type = q.url.queryParameters['type'] ?? 'p';
    if (id.isEmpty) return _error('no id');
    final marks = db.bookmarks.putIfAbsent(u.id, () => {});
    if (on) {
      marks[id] = type;
    } else {
      marks.remove(id);
    }
    return _ok({});
  }

  // ---------------------------------------------------------------- uploads
  final _files = <String, (String, Uint8List)>{};

  Future<Response> upload(Request q) async {
    final u = _user(q);
    if (u == null) return _error('not authorized');
    final form = await _multipart(q);
    final bytes = form.file;
    final page = db.pages[form.fields['pageId']];
    if (bytes == null || page == null) return _error('bad request');
    final name = form.fileName ?? 'file';
    final id = db.newId('m');
    _files[id] = (name, bytes);
    final url = '/media/$id/${Uri.encodeComponent(name)}';
    final isImage = RegExp(r'\.(png|jpe?g|gif|webp|heic)$', caseSensitive: false).hasMatch(name);
    final size = bytes.length > 1024 * 1024 ? '${(bytes.length / 1024 / 1024).toStringAsFixed(1)} MB' : '${(bytes.length / 1024).ceil()} KB';
    final discussionId = form.fields['discussionId'] ?? '';
    final replyId = form.fields['replayId'] ?? '';
    if (replyId.isEmpty) {
      final d = MDiscussion(db.newId('d'), page.ws, page.id, u.id, name, DateTime.now(),
          type: isImage ? 'img' : 'file', url: url, fileName: name, size: size);
      db.discussions[d.id] = d;
    } else {
      final d = db.discussions[discussionId];
      if (d == null) return _error('no discussion');
      final r = MReply(db.newId('r'), d.id, u.id, name, DateTime.now(), type: isImage ? 'img' : 'file', url: url, fileName: name, size: size);
      db.replies[r.id] = r;
    }
    return _ok({'link': '$publicUrl$url'});
  }

  Response media(Request q, String id, String name) {
    final hit = _files[id];
    if (hit != null) {
      return Response.ok(hit.$2, headers: {'content-type': lookupMimeType(hit.$1) ?? 'application/octet-stream'});
    }
    // Sample files for demo pages: a short text so downloads open something.
    final text = 'Shura demo file: ${Uri.decodeComponent(name)}\nThis file comes from the mock server.\n';
    return Response.ok(utf8.encode(text), headers: {'content-type': 'text/plain; charset=utf-8'});
  }

  Future<_Form> _multipart(Request q) async {
    final type = q.headers['content-type'] ?? '';
    final m = RegExp(r'boundary=(.+)$').firstMatch(type);
    final form = _Form();
    if (m == null) return form;
    final boundary = m.group(1)!.replaceAll('"', '');
    await for (final part in MimeMultipartTransformer(boundary).bind(q.read())) {
      final disp = part.headers['content-disposition'] ?? '';
      final name = RegExp(r'name="([^"]*)"').firstMatch(disp)?.group(1) ?? '';
      final filename = RegExp(r'filename="([^"]*)"').firstMatch(disp)?.group(1);
      final bytes = <int>[];
      await for (final chunk in part) {
        bytes.addAll(chunk);
      }
      if (filename != null) {
        form.file = Uint8List.fromList(bytes);
        form.fileName = filename;
      } else {
        form.fields[name] = utf8.decode(bytes);
      }
    }
    return form;
  }
}

class _Form {
  final fields = <String, String>{};
  Uint8List? file;
  String? fileName;
}
