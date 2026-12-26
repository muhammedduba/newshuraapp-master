import 'json_read.dart';

/// Activity type the server uses for "you were mentioned".
const mentionActivity = '-3';

class ActivityEvent {
  const ActivityEvent({
    this.sId,
    this.status,
    this.byUserId,
    this.memberName,
    this.pageName,
    this.pageId,
    this.date,
    this.activityType,
    this.iconClass,
    this.icon,
    this.eventText,
  });

  final String? sId;
  final String? status;
  final String? byUserId;
  final String? memberName;
  final String? pageName;
  final String? pageId;
  final String? date;
  final String? activityType;
  final String? iconClass;
  final String? icon;

  /// Short HTML sentence such as "<b>Rana</b> replied to a discussion".
  final String? eventText;

  bool get isMention => activityType == mentionActivity;
  bool get isUpdate => activityType == '15' || activityType == '4';

  factory ActivityEvent.fromJson(Map<String, dynamic> j) {
    final icon = jMap(j['icon']);
    return ActivityEvent(
      sId: jStr(j['_id']),
      status: jStr(j['status']),
      byUserId: jStr(j['byUserId']),
      memberName: jStr(j['memberName']),
      pageName: jStr(j['pageName']),
      pageId: jStr(j['page_id']),
      date: jStr(j['date']),
      activityType: jStr(j['activity_type']),
      iconClass: jStr(icon?['class']),
      icon: jStr(icon?['icon']),
      eventText: jStr(icon?['eventText']),
    );
  }
}

/// One page (or folder) with what happened on it.
class ActivityGroup {
  const ActivityGroup({this.sId, this.name, this.type, this.events = const [], this.yellowCount = 0, this.greenCount = 0, this.mentionsCount = 0});

  final String? sId;
  final String? name;
  final String? type;
  final List<ActivityEvent> events;
  final int yellowCount;
  final int greenCount;
  final int mentionsCount;

  factory ActivityGroup.fromJson(Map<String, dynamic> j) => ActivityGroup(
        sId: jStr(j['_id']),
        name: jStr(j['name']),
        type: jStr(j['type']),
        events: jList(j['data'], ActivityEvent.fromJson),
        yellowCount: jInt(j['yellowCount']) ?? 0,
        greenCount: jInt(j['greenCount']) ?? 0,
        mentionsCount: jInt(j['mentionsCount']) ?? 0,
      );
}

/// Bookmarks and recent files share this shape; type 'f' is a folder.
class SavedItem {
  const SavedItem({this.sId, this.name, this.type, this.date});
  final String? sId;
  final String? name;
  final String? type;
  final String? date;

  bool get isFolder => type == 'f' || type == '';

  factory SavedItem.fromJson(Map<String, dynamic> j) =>
      SavedItem(sId: jStr(j['_id']), name: jStr(j['name']), type: jStr(j['type']), date: jStr(j['date']));
}
