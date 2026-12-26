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
import '../../core/widgets/large_title.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../data/models/tree.dart';
import '../../data/repositories/files_repository.dart';
import '../common/item_tile.dart';
import '../page_viewer/page_info_sheet.dart';
import '../page_viewer/page_viewer_page.dart';
import '../shell/me_sheet.dart';
import 'files_cubit.dart';
import 'item_actions.dart';

/// Set by the "pick a page" flow (moving a discussion): tapping a page
/// returns it instead of opening it.
class PickScope extends InheritedWidget {
  const PickScope({super.key, required this.onPick, required super.child});
  final void Function(PageItem page) onPick;

  static PickScope? of(BuildContext context) => context.getInheritedWidgetOfExactType<PickScope>();

  @override
  bool updateShouldNotify(covariant PickScope oldWidget) => false;
}

/// Opens a full-screen picker; resolves to the chosen page id.
Future<String?> pickPage(BuildContext context) {
  return presentLayer<String>(
    context,
    Builder(builder: (layer) {
      return PickScope(
        onPick: (page) => Navigator.of(layer, rootNavigator: true).pop(page.sId),
        child: Navigator(
          onGenerateInitialRoutes: (_, _) => [
            MaterialPageRoute(builder: (_) => const FilesPage(picking: true)),
          ],
        ),
      );
    }),
  );
}

class FilesPage extends StatelessWidget {
  const FilesPage({super.key, this.folderId = '', this.name, this.isTab = false, this.picking = false});

  final String folderId;
  final String? name;
  final bool isTab;
  final bool picking;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FilesCubit(sl<FilesRepository>(), folderId)..load(),
      child: _FilesView(page: this),
    );
  }
}

class _FilesView extends StatefulWidget {
  const _FilesView({required this.page});
  final FilesPage page;

  @override
  State<_FilesView> createState() => _FilesViewState();
}

class _FilesViewState extends State<_FilesView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _title(BuildContext context, FilesState s) {
    if (widget.page.picking && widget.page.folderId.isEmpty) return context.t('selected_a_page');
    if (widget.page.isTab || widget.page.folderId.isEmpty) return context.t('files');
    final path = s.tree?.folderPath ?? const [];
    return widget.page.name ?? (path.isNotEmpty ? path.last.name ?? '' : context.t('files'));
  }

  void _openFolder(BuildContext context, Folder f) {
    if (f.id == null) return;
    pushPage(context, FilesPage(folderId: f.id!, name: f.name, picking: widget.page.picking), name: 'folder:${f.id}');
  }

  void _openPage(BuildContext context, PageItem pg) {
    final pick = PickScope.of(context);
    if (pick != null) {
      pick.onPick(pg);
      return;
    }
    if (pg.sId == null) return;
    pushPage(context, PageViewerPage(pageId: pg.sId!, name: pg.name, type: pg.type));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FilesCubit>();
    final s = context.watch<FilesCubit>().state;
    final p = context.pal;
    final picking = widget.page.picking;

    return Scaffold(
      backgroundColor: p.canvas,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          LargeTitleBar(
            title: _title(context, s),
            subtitle: picking && widget.page.folderId.isEmpty ? context.t('pick_page_hint') : null,
            showBack: !widget.page.isTab && !(picking && widget.page.folderId.isEmpty),
            leading: picking && widget.page.folderId.isEmpty
                ? Pressable(
                    onTap: () => Navigator.of(context, rootNavigator: true).pop(),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(context.t('cancel'), style: context.type.labelLarge!.copyWith(color: p.brand)),
                    ),
                  )
                : null,
            actions: [if (widget.page.isTab) const MeButton()],
            bottomHeight: 58,
            bottom: Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
              child: _SearchField(controller: _search, onChanged: cubit.search),
            ),
          ),
          if (!s.inSearch) CupertinoSliverRefreshControl(onRefresh: cubit.load),
          SliverToBoxAdapter(
            child: FadeSwitch(
              child: KeyedSubtree(
                key: ValueKey('${s.inSearch}-${s.loading}-${s.searching}-${s.failure != null}-${s.query.isEmpty}'),
                child: s.inSearch ? _results(context, s) : _folder(context, s),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + (widget.page.isTab ? 110 : 32))),
        ],
      ),
    );
  }

  Widget _folder(BuildContext context, FilesState s) {
    if (s.loading) return const Padding(padding: EdgeInsets.only(top: 8), child: SkeletonList(count: 6));
    if (s.failure != null && s.tree == null) {
      return ErrorState(
        message: context.t(s.failure!.messageKey),
        retryLabel: context.t('try_again'),
        onRetry: () => context.read<FilesCubit>().load(),
      );
    }
    final tree = s.tree ?? const Tree();
    if (tree.isEmpty) return EmptyState(title: context.t('folder_empty'), message: context.t('folder_empty_hint'));
    final path = tree.folderPath;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (path.length > 1 && !widget.page.isTab) _Crumbs(path: path, picking: widget.page.picking),
      if (tree.folders.isNotEmpty) ...[
        SectionLabel(context.tf('n_folders', {'n': tree.folders.length})),
        RiseIn(
          child: TileGroup(children: [
            for (final f in tree.folders)
              ItemTile(
                kind: FileKind.folder,
                title: f.name ?? '',
                locked: f.isPrivate,
                onTap: () => _openFolder(context, f),
                onLongPress: widget.page.picking || f.id == null
                    ? null
                    : () => showItemActions(context, id: f.id!, name: f.name, kind: FileKind.folder, bookmarked: false),
              ),
          ]),
        ),
      ],
      if (tree.pages.isNotEmpty) ...[
        SectionLabel(context.tf('n_pages', {'n': tree.pages.length})),
        RiseIn(
          delay: const Duration(milliseconds: 70),
          child: TileGroup(children: [for (final pg in tree.pages) _pageTile(context, pg)]),
        ),
      ],
    ]);
  }

  Widget _pageTile(BuildContext context, PageItem pg) {
    final p = context.pal;
    final kind = FileKind.of(pg.type);
    return ItemTile(
      kind: kind,
      title: pg.name ?? '',
      subtitle: context.t(kind.labelKey),
      chevron: !widget.page.picking,
      trailing: widget.page.picking
          ? Icon(Icons.radio_button_unchecked_rounded, color: p.inkFaint, size: 22)
          : AnimatedScale(
              scale: pg.isBookmark ? 1 : 0,
              duration: Motion.base,
              curve: Motion.pop,
              child: ShuraIcon('bookmark', size: 16, color: p.gold),
            ),
      onTap: () => _openPage(context, pg),
      onLongPress: widget.page.picking || pg.sId == null
          ? null
          : () => showItemActions(
                context,
                id: pg.sId!,
                name: pg.name,
                kind: kind,
                bookmarked: pg.isBookmark,
                onOpen: () => _openPage(context, pg),
                onInfo: () => showPageInfo(context, pg.sId!, pg.name),
                onBookmarkChanged: (_) => context.read<FilesCubit>().toggleBookmark(pg),
              ),
    );
  }

  Widget _results(BuildContext context, FilesState s) {
    if (s.searching) return const Padding(padding: EdgeInsets.only(top: 8), child: SkeletonList(count: 4));
    final r = s.results ?? const Tree();
    if (r.isEmpty) return EmptyState(title: context.t('no_files_found'), message: context.tf('no_results_for', {'q': s.query.trim()}));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionLabel(context.tf('n_results', {'n': r.folders.length + r.pages.length})),
      RiseIn(
        child: TileGroup(children: [
          for (final f in r.folders)
            ItemTile(kind: FileKind.folder, title: f.name ?? '', locked: f.isPrivate, onTap: () => _openFolder(context, f)),
          for (final pg in r.pages) _pageTile(context, pg),
        ]),
      ),
    ]);
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final has = widget.controller.text.isNotEmpty;
    return SizedBox(
      height: 42,
      child: TextField(
        controller: widget.controller,
        onChanged: (v) {
          setState(() {});
          widget.onChanged(v);
        },
        textInputAction: TextInputAction.search,
        style: context.type.bodyMedium,
        decoration: InputDecoration(
          hintText: context.t('search_in_files'),
          contentPadding: EdgeInsets.zero,
          prefixIcon: Padding(padding: const EdgeInsets.all(11), child: ShuraIcon('search', size: 18, color: p.inkFaint)),
          suffixIcon: AnimatedOpacity(
            opacity: has ? 1 : 0,
            duration: Motion.quick,
            child: IgnorePointer(
              ignoring: !has,
              child: Pressable(
                onTap: () {
                  widget.controller.clear();
                  setState(() {});
                  widget.onChanged('');
                },
                child: Icon(Icons.cancel_rounded, color: p.inkFaint, size: 18),
              ),
            ),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

/// Where you are: tap a crumb to go back up to it.
class _Crumbs extends StatelessWidget {
  const _Crumbs({required this.path, required this.picking});
  final List<FolderPath> path;
  final bool picking;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: path.length,
        reverse: false,
        separatorBuilder: (_, _) => Icon(context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 18, color: p.inkFaint),
        itemBuilder: (context, i) {
          final last = i == path.length - 1;
          final c = path[i];
          return Center(
            child: Pressable(
              onTap: last
                  ? null
                  : () {
                      final nav = Navigator.of(context);
                      var found = false;
                      nav.popUntil((r) {
                        if (r.settings.name == 'folder:${c.sId}' || (i == 0 && r.isFirst)) found = true;
                        return found || r.isFirst;
                      });
                      if (!found && c.sId != null) {
                        pushPage(context, FilesPage(folderId: c.sId!, name: c.name, picking: picking), name: 'folder:${c.sId}');
                      }
                    },
              child: AnimatedContainer(
                duration: Motion.base,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: last ? p.goldWash : p.sunk, borderRadius: BorderRadius.circular(99)),
                child: Text(c.name ?? '',
                    style: context.type.labelMedium!.copyWith(color: last ? p.gold : p.inkSoft, fontWeight: last ? FontWeight.w700 : FontWeight.w600)),
              ),
            ),
          );
        },
      ),
    );
  }
}
