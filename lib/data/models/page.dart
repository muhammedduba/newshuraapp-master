import 'json_read.dart';

class Member {
  const Member({this.sId, this.name, this.img, this.shortName, this.status, this.lastSeen});
  final String? sId;
  final String? name;
  final String? img;
  final String? shortName;
  final String? status;
  final String? lastSeen;

  factory Member.fromJson(Map<String, dynamic> j) => Member(
        sId: jStr(j['_id']),
        name: jStr(j['name']),
        img: jStr(j['img']),
        shortName: jStr(j['shortName']),
        status: jStr(j['status']),
        lastSeen: jStr(j['lastSeen']),
      );
}

class PageData {
  const PageData({
    this.sId,
    this.name,
    this.permission,
    this.updatesCount,
    this.isBookmark = false,
    this.creator,
    this.createDate,
    this.text,
    this.type,
    this.folderFather,
    this.fullPath = const [],
    this.lastEditBy,
    this.lastEditDate,
    this.editUrl,
    this.downloadUrl,
    this.directUrl,
  });

  final String? sId;
  final String? name;
  final String? permission;
  final int? updatesCount;
  final bool isBookmark;
  final String? creator;
  final String? createDate;

  /// For "text" pages: the page HTML. For googleDrive pages: the embed link.
  final String? text;
  final String? type;
  final String? folderFather;
  final List<({String? sId, String? name})> fullPath;
  final Member? lastEditBy;
  final String? lastEditDate;
  final String? editUrl;
  final String? downloadUrl;
  final String? directUrl;

  bool get isText => (type ?? '').toLowerCase() == 'text';
  bool get isDrive => (type ?? '').toLowerCase() == 'googledrive';

  factory PageData.fromJson(Map<String, dynamic> j) {
    final last = jMap(j['lastEdit']);
    return PageData(
      sId: jStr(j['_id']),
      name: jStr(j['name']),
      permission: jStr(j['permission']),
      updatesCount: jInt(j['updatesCount']),
      isBookmark: jBool(j['isBookmark']),
      creator: jStr(j['creator']),
      createDate: jStr(j['createDate']),
      text: jStr(j['text']),
      type: jStr(j['type']),
      folderFather: jStr(j['folderFather']),
      fullPath: [
        if (j['fullPath'] is List)
          for (final p in j['fullPath'] as List)
            if (p is Map) (sId: jStr(p['_id']), name: jStr(p['name']))
      ],
      lastEditBy: jMap(last?['member']) == null ? null : Member.fromJson(jMap(last!['member'])!),
      lastEditDate: jStr(last?['date']),
      editUrl: jStr(j['editUrl']),
      downloadUrl: jStr(j['downloadUrl']),
      directUrl: jStr(j['directUrl']),
    );
  }
}

class PageInfo {
  const PageInfo({
    this.views,
    this.creator,
    this.creationDate,
    this.wordCount,
    this.edits,
    this.discussions,
    this.replies,
    this.locked = false,
    this.archived = false,
    this.attachments,
    this.participants = const [],
  });

  final int? views;
  final Member? creator;
  final String? creationDate;
  final int? wordCount;
  final int? edits;
  final int? discussions;
  final int? replies;
  final bool locked;
  final bool archived;
  final int? attachments;
  final List<Member> participants;

  factory PageInfo.fromJson(Map<String, dynamic> j) => PageInfo(
        views: jInt(j['views']),
        creator: jMap(j['creator']) == null ? null : Member.fromJson(jMap(j['creator'])!),
        creationDate: jStr(j['creationDate']),
        wordCount: jInt(j['wordCount']),
        edits: jInt(j['edits']),
        discussions: jInt(j['discussions']),
        replies: jInt(j['replies']),
        locked: jBool(j['locked']),
        archived: jBool(j['archived']),
        attachments: jInt(j['attachments']),
        participants: jList(j['participants'], Member.fromJson),
      );
}
