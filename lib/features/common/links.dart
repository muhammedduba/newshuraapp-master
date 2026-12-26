import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/di.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/local_store.dart';
import '../../core/widgets/toast.dart';

/// Web links for folders and pages, same shape as the old app shared.
abstract final class ShuraLinks {
  static String page(String id) =>
      'https://${AppConfig.linkHost}/v8/client/editPage?pageId=$id&wsId=${sl<LocalStore>().workspaceId ?? ''}';
  static String folder(String id) => 'https://${AppConfig.linkHost}/v8/client/files?currentFolderId=$id';

  static Future<void> copy(BuildContext context, String link, {bool folder = false}) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) {
      Toast.show(context, context.t(folder ? 'toast_for_folder_link_copy' : 'toast_for_page_link_copy'), tone: ToastTone.success);
    }
  }

  static Future<void> share(BuildContext context, String link, String? name) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      text: name == null ? link : '$name\n$link',
      subject: context.t('share_page'),
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }
}
