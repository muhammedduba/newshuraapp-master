import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSliverRefreshControl;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/fade_switch.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/file_kind.dart';
import '../../core/utils/shura_date.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/segmented.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/toast.dart';
import '../../data/models/activity.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/files_repository.dart';
import '../common/item_tile.dart';
import '../common/paged.dart';
import '../files/files_page.dart';
import '../page_viewer/page_viewer_page.dart';
import '../shell/me_sheet.dart';
import 'saved_cubit.dart';

/// Quick access: bookmarks and recently opened pages and folders.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SavedCubit(sl<ActivityRepository>(), sl<FilesRepository>())..loadBookmarks(),
      child: const _View(),
    );
  }
}

void openSaved(BuildContext context, SavedItem item) {
  final id = item.sId;
  if (id == null) return;
  if (item.isFolder) {
    pushPage(context, FilesPage(folderId: id, name: item.name), name: 'folder:$id');
  } else {
    pushPage(context, PageViewerPage(pageId: id, name: item.name));
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SavedCubit>();
    final s = context.watch<SavedCubit>().state;
    final cur = s.tab == 0 ? s.bookmarks : s.recent;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) cubit.more();
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          LargeTitleBar(
            title: context.t('saved'),
            actions: const [MeButton()],
            bottomHeight: 56,
            bottom: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Segmented(labels: [context.t('book_marks'), context.t('recent')], index: s.tab, onChanged: cubit.select),
            ),
          ),
          CupertinoSliverRefreshControl(onRefresh: cubit.refresh),
          SliverToBoxAdapter(
            child: FadeSwitch(
              child: KeyedSubtree(
                key: ValueKey('${s.tab}-${cur.loading}-${cur.items.isEmpty}-${cur.failure != null}'),
                child: s.tab == 0 ? _bookmarks(context, s) : _recent(context, s.recent),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 110)),
        ],
      ),
    );
  }

  Widget _state(BuildContext context, Paged<SavedItem> l, String emptyTitle, String emptyHint) {
    if (l.loading) return const Padding(padding: EdgeInsets.only(top: 8), child: SkeletonList(count: 5));
    if (l.failure != null) {
      return ErrorState(message: context.t(l.failure!.messageKey), retryLabel: context.t('try_again'), onRetry: () => context.read<SavedCubit>().refresh());
    }
    return EmptyState(title: context.t(emptyTitle), message: context.t(emptyHint));
  }

  Widget _bookmarks(BuildContext context, SavedState s) {
    final l = s.bookmarks;
    if (l.loading || l.items.isEmpty) return _state(context, l, 'no_bookmarks_title', 'no_bookmarks_hint');
    final p = context.pal;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 6),
      RiseIn(
        child: TileGroup(children: [
          for (final item in l.items)
            AnimatedOpacity(
              duration: Motion.base,
              opacity: s.removed.contains(item.sId) ? .45 : 1,
              child: ItemTile(
                kind: item.isFolder ? FileKind.folder : FileKind.shura,
                title: item.name ?? '',
                subtitle: context.t(item.isFolder ? 'kind_folder' : 'kind_page'),
                chevron: false,
                onTap: () => openSaved(context, item),
                trailing: Pressable(
                  scale: .82,
                  onTap: () async {
                    final ok = await context.read<SavedCubit>().toggle(item);
                    if (!ok && context.mounted) Toast.show(context, context.t('some_thing_went_wrong'), tone: ToastTone.error);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(s.removed.contains(item.sId)),
                      tween: Tween(begin: .6, end: 1),
                      duration: Motion.calm,
                      curve: Motion.pop,
                      builder: (_, v, c) => Transform.scale(scale: v, child: c),
                      child: ShuraIcon('bookmark', size: 20, color: s.removed.contains(item.sId) ? p.inkFaint : p.gold),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }

  Widget _recent(BuildContext context, Paged<SavedItem> l) {
    if (l.loading || l.items.isEmpty) return _state(context, l, 'no_recent_title', 'no_recent_hint');
    final lang = Localizations.localeOf(context).toLanguageTag();
    final groups = <String, List<SavedItem>>{};
    for (final item in l.items) {
      final d = parseShuraDate(item.date);
      final key = d == null ? context.t('earlier') : dayLabel(d, locale: lang, t: context.t);
      groups.putIfAbsent(key, () => []).add(item);
    }
    var i = 0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final e in groups.entries) ...[
        SectionLabel(e.key),
        RiseIn.index(
          i++,
          child: TileGroup(children: [
            for (final item in e.value)
              ItemTile(
                kind: item.isFolder ? FileKind.folder : FileKind.of(item.type?.isEmpty ?? true ? 'text' : item.type),
                title: item.name ?? '',
                subtitle: friendlyDate(item.date, locale: lang, t: context.t),
                onTap: () => openSaved(context, item),
              ),
          ]),
        ),
      ],
    ]);
  }
}
