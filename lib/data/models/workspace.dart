import 'json_read.dart';

class Workspace {
  const Workspace({this.workspaceId, this.name, this.image, this.placeName, this.memberCount, this.newMessage, this.newMention});

  final String? workspaceId;
  final String? name;
  final String? image;
  final String? placeName;
  final int? memberCount;
  final int? newMessage;
  final int? newMention;

  factory Workspace.fromJson(Map<String, dynamic> j) => Workspace(
        workspaceId: jStr(j['_id']),
        name: jStr(j['name']),
        image: jStr(j['img']),
        placeName: jStr(j['placeName']),
        memberCount: jInt(j['memberCount']),
        newMessage: jInt(j['newMessage']),
        newMention: jInt(j['newMention']),
      );

  Map<String, dynamic> toJson() => {
        '_id': workspaceId,
        'name': name,
        'img': image,
        'placeName': placeName,
        'memberCount': memberCount,
        'newMessage': newMessage,
        'newMention': newMention,
      };
}

class WorkspaceList {
  const WorkspaceList({required this.workspaces, this.selectedWs});
  final List<Workspace> workspaces;
  final String? selectedWs;

  factory WorkspaceList.fromJson(Map<String, dynamic> j) => WorkspaceList(
        workspaces: jList(j['hisWorkspaces'], Workspace.fromJson),
        selectedWs: jStr(j['selectedWs']),
      );

  Map<String, dynamic> toJson() =>
      {'hisWorkspaces': [for (final w in workspaces) w.toJson()], 'selectedWs': selectedWs};
}
