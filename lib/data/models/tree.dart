import 'json_read.dart';

class Folder {
  const Folder({this.id, this.name, this.isPrivate = false});
  final String? id;
  final String? name;
  final bool isPrivate;

  factory Folder.fromJson(Map<String, dynamic> j) =>
      Folder(id: jStr(j['_id']), name: jStr(j['name']), isPrivate: jBool(j['isPrivte']));
}

class FolderPath {
  const FolderPath({this.sId, this.name});
  final String? sId;
  final String? name;
  factory FolderPath.fromJson(Map<String, dynamic> j) => FolderPath(sId: jStr(j['_id']), name: jStr(j['name']));
}

class PageItem {
  const PageItem({this.sId, this.name, this.type, this.downloadUrl, this.isBookmark = false});
  final String? sId;
  final String? name;
  final String? type;
  final String? downloadUrl;
  final bool isBookmark;

  factory PageItem.fromJson(Map<String, dynamic> j) => PageItem(
        sId: jStr(j['_id']),
        name: jStr(j['name']),
        type: jStr(j['type']),
        downloadUrl: jStr(j['downloadUrl']),
        isBookmark: jBool(j['isBookmark']),
      );
}

class Tree {
  const Tree({this.folders = const [], this.folderPath = const [], this.pages = const []});
  final List<Folder> folders;
  final List<FolderPath> folderPath;
  final List<PageItem> pages;

  bool get isEmpty => folders.isEmpty && pages.isEmpty;

  factory Tree.fromJson(Map<String, dynamic>? j) => j == null
      ? const Tree()
      : Tree(
          folders: jList(j['folders'], Folder.fromJson),
          folderPath: jList(j['folderPath'], FolderPath.fromJson),
          pages: jList(j['pages'], PageItem.fromJson),
        );
}
