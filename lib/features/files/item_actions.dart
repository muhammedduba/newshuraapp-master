import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/file_kind.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/toast.dart';
import '../../data/repositories/files_repository.dart';
import '../common/links.dart';

/// Long-press sheet for a folder or a page.
Future<void> showItemActions(
  BuildContext context, {
  required String id,
  required String? name,
  required FileKind kind,
  bool? bookmarked,
  VoidCallback? onOpen,
  VoidCallback? onInfo,
  ValueChanged<bool>? onBookmarkChanged,
}) {
  final folder = kind == FileKind.folder;
  final link = folder ? ShuraLinks.folder(id) : ShuraLinks.page(id);
  return showSheet(context, (sheet) {
    final p = sheet.pal;
    final actions = <(String, String, VoidCallback)>[
      if (onOpen != null) ('eye', 'open_file', onOpen),
      if (onInfo != null) ('info', 'page_info', onInfo),
      ('share', 'share', () => ShuraLinks.share(context, link, name)),
      ('quote', 'copy_link', () => ShuraLinks.copy(context, link, folder: folder)),
      if (bookmarked != null)
        (
          'bookmark',
          bookmarked ? 'remove_page_from_bookmarks' : 'add_page_to_bookmarks',
          () async {
            try {
              await sl<FilesRepository>().setBookmark(id, on: !bookmarked, type: folder ? 'f' : 'p');
              onBookmarkChanged?.call(!bookmarked);
              if (context.mounted) {
                Toast.show(context, context.t(bookmarked ? 'bookmark_removed' : 'bookmark_added'), tone: ToastTone.success);
              }
            } catch (_) {
              if (context.mounted) Toast.show(context, context.t('some_thing_went_wrong'), tone: ToastTone.error);
            }
          }
        ),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: 18),
          Row(children: [
            PageGlyph(kind: kind, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: sheet.type.titleMedium),
                Text(sheet.t(kind.labelKey), style: sheet.type.bodySmall),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          for (var i = 0; i < actions.length; i++)
            RiseIn.index(
              i,
              stepMs: 35,
              distance: 8,
              child: Pressable(
                scale: .98,
                onTap: () {
                  Navigator.pop(sheet);
                  actions[i].$3();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  child: Row(children: [
                    ShuraIcon(actions[i].$1, size: 21, color: actions[i].$1 == 'bookmark' && bookmarked == true ? p.gold : p.inkSoft),
                    const SizedBox(width: 14),
                    Text(sheet.t(actions[i].$2), style: sheet.type.titleSmall),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }, scroll: false);
}
