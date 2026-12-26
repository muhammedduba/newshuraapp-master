import 'json_read.dart';

/// Content kinds a discussion or a reply can carry.
abstract final class PostType {
  static const text = 'text';
  static const image = 'img';
}

/// Discussion states on the server: 0 open, 1 locked (closed), 4 archived.
abstract final class DiscussionState {
  static const open = 0;
  static const locked = 1;
  static const archived = 4;
}

class Reply {
  const Reply({
    this.id,
    this.writerImg,
    this.writer,
    this.date,
    this.memberId,
    this.likeCount = 0,
    this.disLikeCount = 0,
    this.likedByMe = false,
    this.content,
    this.type,
    this.url,
    this.fileName,
    this.size,
  });

  final String? id;
  final String? writerImg;
  final String? writer;
  final String? date;
  final String? memberId;
  final int likeCount;
  final int disLikeCount;
  final bool likedByMe;
  final String? content;
  final String? type;
  final String? url;
  final String? fileName;
  final String? size;

  bool get isText => (type ?? PostType.text) == PostType.text;
  bool get isImage => type == PostType.image;

  factory Reply.fromJson(Map<String, dynamic> j) => Reply(
        id: jStr(j['id']),
        writerImg: jStr(j['writerImg']),
        writer: jStr(j['writer']),
        date: jStr(j['date']),
        memberId: jStr(j['memberId']),
        likeCount: jInt(j['likeCount']) ?? 0,
        disLikeCount: jInt(j['disLikeCount']) ?? 0,
        likedByMe: jBool(j['likedByMe']),
        content: jStr(j['content']),
        type: jStr(j['type']),
        url: jStr(j['url']),
        fileName: jStr(j['fileName']),
        size: jStr(j['size']),
      );

  Reply copyWith({int? likeCount, bool? likedByMe}) => Reply(
        id: id,
        writerImg: writerImg,
        writer: writer,
        date: date,
        memberId: memberId,
        likeCount: likeCount ?? this.likeCount,
        disLikeCount: disLikeCount,
        likedByMe: likedByMe ?? this.likedByMe,
        content: content,
        type: type,
        url: url,
        fileName: fileName,
        size: size,
      );
}

class ReplyOverview {
  const ReplyOverview({this.writer, this.writerImg});
  final String? writer;
  final String? writerImg;
  factory ReplyOverview.fromJson(Map<String, dynamic> j) =>
      ReplyOverview(writer: jStr(j['writer']), writerImg: jStr(j['writerImg']));
}

class Discussion {
  const Discussion({
    this.sId,
    this.writer,
    this.writerImg,
    this.content,
    this.lastOpenDate,
    this.commenterId,
    this.state = DiscussionState.open,
    this.wsId,
    this.pageId,
    this.pageName,
    this.likeCount = 0,
    this.disLikeCount = 0,
    this.newEvent = 0,
    this.likedByMe = false,
    this.newReplies = const [],
    this.repliesCount = 0,
    this.lastReply,
    this.replyOverview = const [],
    this.type,
    this.url,
    this.fileName,
    this.size,
    this.unread = 0,
  });

  final String? sId;
  final String? writer;
  final String? writerImg;
  final String? content;
  final String? lastOpenDate;
  final String? commenterId;
  final int state;
  final String? wsId;

  /// The page this discussion lives on (dashboard items carry it in `activity.page`).
  final String? pageId;
  final String? pageName;
  final int likeCount;
  final int disLikeCount;
  final int newEvent;
  final bool likedByMe;
  final List<Reply> newReplies;
  final int repliesCount;
  final String? lastReply;
  final List<ReplyOverview> replyOverview;
  final String? type;
  final String? url;
  final String? fileName;
  final String? size;
  final int unread;

  bool get isLocked => state == DiscussionState.locked;
  bool get isArchived => state == DiscussionState.archived;
  bool get isImage => type == PostType.image;
  bool get isText => (type ?? PostType.text) == PostType.text;
  bool get isFile => !isText && !isImage;

  factory Discussion.fromJson(Map<String, dynamic> j) {
    final page = jMap(jMap(j['activity'])?['page']);
    return Discussion(
      sId: jStr(j['_id']),
      writer: jStr(j['writer']),
      writerImg: jStr(j['writerImg']),
      content: jStr(j['content']),
      lastOpenDate: jStr(j['last_open_date']),
      commenterId: jStr(j['commenter_id']),
      state: jInt(j['state']) ?? DiscussionState.open,
      wsId: jStr(j['wsId']),
      pageId: jStr(page?['_id']) ?? jStr(j['pageId']),
      pageName: jStr(page?['name']),
      likeCount: jInt(j['likeCount']) ?? 0,
      disLikeCount: jInt(j['disLikeCount']) ?? 0,
      newEvent: jInt(j['newEvent']) ?? 0,
      likedByMe: jBool(j['likedByMe']),
      newReplies: jList(j['newReplies'], Reply.fromJson),
      repliesCount: jInt(j['repliesCount']) ?? 0,
      lastReply: jStr(j['lastReply']),
      replyOverview: jList(j['replysOverview'], ReplyOverview.fromJson),
      type: jStr(j['type']),
      url: jStr(j['url']),
      fileName: jStr(j['fileName']),
      size: jStr(j['size']),
      unread: jInt(j['unread']) ?? 0,
    );
  }

  Discussion copyWith({int? likeCount, bool? likedByMe, int? state, int? repliesCount, int? unread}) => Discussion(
        sId: sId,
        writer: writer,
        writerImg: writerImg,
        content: content,
        lastOpenDate: lastOpenDate,
        commenterId: commenterId,
        state: state ?? this.state,
        wsId: wsId,
        pageId: pageId,
        pageName: pageName,
        likeCount: likeCount ?? this.likeCount,
        disLikeCount: disLikeCount,
        newEvent: newEvent,
        likedByMe: likedByMe ?? this.likedByMe,
        newReplies: newReplies,
        repliesCount: repliesCount ?? this.repliesCount,
        lastReply: lastReply,
        replyOverview: replyOverview,
        type: type,
        url: url,
        fileName: fileName,
        size: size,
        unread: unread ?? this.unread,
      );
}
