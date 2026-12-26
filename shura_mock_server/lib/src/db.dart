import 'seed.dart';

class MUser {
  MUser(this.id, this.name, this.email, this.password, {this.img = '', this.short = ''});
  final String id;
  String name;
  final String email;
  final String password;
  String img;
  final String short;
  Map<String, Object?> member() =>
      {'_id': id, 'name': name, 'img': img, 'shortName': short, 'status': 'online', 'lastSeen': ''};
}

class MWorkspace {
  MWorkspace(this.id, this.name, this.place, this.members);
  final String id;
  final String name;
  final String place;
  final List<String> members;
}

class MFolder {
  MFolder(this.id, this.ws, this.parent, this.name, {this.private = false});
  final String id;
  final String ws;
  final String? parent;
  final String name;
  final bool private;
}

class MPage {
  MPage(this.id, this.ws, this.folder, this.name, this.type,
      {this.text = '', required this.creator, required this.created, String? editor, DateTime? edited, this.views = 0, this.edits = 0, this.locked = false})
      : editor = editor ?? creator,
        edited = edited ?? created;
  final String id;
  final String ws;
  String folder;
  final String name;
  final String type;
  final String text;
  final String creator;
  final DateTime created;
  String editor;
  DateTime edited;
  int views;
  int edits;
  bool locked;
}

class MDiscussion {
  MDiscussion(this.id, this.ws, this.page, this.writer, this.content, this.created,
      {this.type = 'text', this.url, this.fileName, this.size, Set<String>? likes, Set<String>? unread, this.state = 0})
      : likes = likes ?? {},
        unreadFor = unread ?? {};
  final String id;
  final String ws;
  String page;
  final String writer;
  final String content;
  final DateTime created;
  final String type;
  final String? url;
  final String? fileName;
  final String? size;
  final Set<String> likes;
  final Set<String> unreadFor;
  int state;
}

class MReply {
  MReply(this.id, this.discussion, this.writer, this.content, this.created, {this.type = 'text', this.url, this.fileName, this.size, Set<String>? likes})
      : likes = likes ?? {};
  final String id;
  final String discussion;
  final String writer;
  final String content;
  final DateTime created;
  final String type;
  final String? url;
  final String? fileName;
  final String? size;
  final Set<String> likes;
}

class MHistory {
  MHistory(this.user, this.ws, this.itemId, this.isFolder, this.at);
  final String user;
  final String ws;
  final String itemId;
  final bool isFolder;
  DateTime at;
}

/// Everything the mock server knows. Fresh per handler, so tests start clean.
class MockDb {
  MockDb({DateTime? now}) : now = now ?? DateTime.now() {
    seed(this);
  }

  final DateTime now;
  final users = <String, MUser>{};
  final workspaces = <String, MWorkspace>{};
  final folders = <String, MFolder>{};
  final pages = <String, MPage>{};
  final discussions = <String, MDiscussion>{};
  final replies = <String, MReply>{};
  final history = <MHistory>[];

  /// user -> bookmarked ids (pages "p" or folders "f").
  final bookmarks = <String, Map<String, String>>{};

  /// token -> user id; user id -> selected workspace.
  final tokens = <String, String>{};
  final selectedWs = <String, String>{};

  int _seq = 1000;
  String newId(String prefix) => '$prefix${_seq++}';

  DateTime ago({int days = 0, int hours = 0, int minutes = 0}) => now.subtract(Duration(days: days, hours: hours, minutes: minutes));

  List<MReply> repliesOf(String discussionId) =>
      replies.values.where((r) => r.discussion == discussionId).toList()..sort((a, b) => a.created.compareTo(b.created));

  DateTime lastActivity(MDiscussion d) {
    final rs = repliesOf(d.id);
    return rs.isEmpty ? d.created : rs.last.created;
  }

  bool mentions(String text, MUser u) {
    final first = u.name.split(' ').first;
    return text.contains('@$first') || text.contains('@${u.name.replaceAll(' ', '_')}');
  }
}
