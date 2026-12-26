import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:material_ui/material_ui.dart';

/// A shurasystem.com link the app was opened with:
///   /v8/client/files?currentFolderId=ID
///   /v8/client/editPage?pageId=ID&wsId=WS
sealed class ShuraLink {
  const ShuraLink();

  static ShuraLink? parse(Uri uri) {
    final seg = uri.pathSegments;
    if (seg.isEmpty) return null;
    final last = seg.length >= 3 ? seg[2] : seg.last;
    if (last == 'files') {
      final id = uri.queryParameters['currentFolderId'];
      return FolderLink(id ?? '');
    }
    if (last == 'editPage') {
      final id = uri.queryParameters['pageId'];
      if (id == null || id.isEmpty) return null;
      return PageLink(id, uri.queryParameters['wsId']);
    }
    return null;
  }
}

class FolderLink extends ShuraLink {
  const FolderLink(this.folderId);
  final String folderId;
}

class PageLink extends ShuraLink {
  const PageLink(this.pageId, this.wsId);
  final String pageId;
  final String? wsId;
}

/// Holds a link until the signed-in shell can open it.
class DeepLinks {
  final pending = ValueNotifier<ShuraLink?>(null);
  StreamSubscription<Uri>? _sub;

  Future<void> start() async {
    try {
      final links = AppLinks();
      final first = await links.getInitialLink();
      if (first != null) pending.value = ShuraLink.parse(first);
      _sub = links.uriLinkStream.listen((u) => pending.value = ShuraLink.parse(u));
    } catch (_) {
      // Not available on this platform (tests, desktop); nothing to do.
    }
  }

  ShuraLink? take() {
    final v = pending.value;
    pending.value = null;
    return v;
  }

  void dispose() => _sub?.cancel();
}
