import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
import '../../core/widgets/avatar.dart';
import '../../core/widgets/html_view.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../../core/widgets/toast.dart';
import '../../data/models/page.dart';
import '../../data/repositories/files_repository.dart';
import '../common/links.dart';
import '../common/open_file.dart';
import '../common/post_content.dart';
import '../discussions/discussions_page.dart';
import 'page_info_sheet.dart';
import 'page_viewer_cubit.dart';

class PageViewerPage extends StatelessWidget {
  const PageViewerPage({super.key, required this.pageId, this.name, this.type});
  final String pageId;
  final String? name;
  final String? type;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PageViewerCubit(sl<FilesRepository>(), pageId)..load(),
      child: _View(fallbackName: name),
    );
  }
}

class _View extends StatelessWidget {
  const _View({this.fallbackName});
  final String? fallbackName;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final cubit = context.read<PageViewerCubit>();
    final s = context.watch<PageViewerCubit>().state;
    final page = s.page;
    final name = page?.name ?? fallbackName ?? '';
    final path = page?.fullPath.map((e) => e.name ?? '').where((e) => e.isNotEmpty).join('  ›  ');

    return Scaffold(
      backgroundColor: p.canvas,
      body: Stack(children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            LargeTitleBar(
              title: name,
              subtitle: (path == null || path.isEmpty) ? null : path,
              showBack: true,
              actions: [
                _BookmarkAction(on: s.bookmarked, onTap: () async {
                  final ok = await cubit.toggleBookmark();
                  if (!context.mounted) return;
                  Toast.show(
                    context,
                    context.t(!ok ? 'some_thing_went_wrong' : (cubit.state.bookmarked ? 'bookmark_added' : 'bookmark_removed')),
                    tone: ok ? ToastTone.success : ToastTone.error,
                  );
                }),
                RoundIcon(
                  tooltip: context.t('more'),
                  onTap: () => _more(context, page, name),
                  child: Icon(Icons.more_horiz_rounded, color: p.ink),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: FadeSwitch(
                child: KeyedSubtree(
                  key: ValueKey('${s.loading}-${page != null}-${s.failure != null}'),
                  child: _content(context, s),
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 110)),
          ],
        ),
        if (page != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 18,
            child: Center(
              child: RiseIn(
                delay: const Duration(milliseconds: 260),
                distance: 30,
                child: _DiscussionsPill(
                  count: s.info?.discussions,
                  onTap: () => pushPage(context, DiscussionsPage(pageId: page.sId ?? '', pageName: name)),
                ),
              ),
            ),
          ),
      ]),
    );
  }

  void _more(BuildContext context, PageData? page, String name) {
    final id = page?.sId;
    if (id == null) return;
    final p = context.pal;
    final open = page?.directUrl ?? page?.editUrl;
    final items = <(IconData, String, VoidCallback)>[
      (Icons.info_outline_rounded, 'page_info', () => showPageInfo(context, id, name)),
      (Icons.ios_share_rounded, 'share', () => ShuraLinks.share(context, ShuraLinks.page(id), name)),
      (Icons.link_rounded, 'copy_link', () => ShuraLinks.copy(context, ShuraLinks.page(id))),
      if (open != null && open.startsWith('http'))
        (Icons.open_in_browser_rounded, 'open_in_browser', () => launchUrl(Uri.parse(open), mode: LaunchMode.externalApplication)),
    ];
    showSheet(context, (sheet) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
              const SizedBox(height: 12),
              for (var i = 0; i < items.length; i++)
                RiseIn.index(
                  i,
                  stepMs: 35,
                  distance: 8,
                  child: Pressable(
                    scale: .98,
                    onTap: () {
                      Navigator.pop(sheet);
                      items[i].$3();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
                      child: Row(children: [
                        Icon(items[i].$1, color: p.inkSoft, size: 22),
                        const SizedBox(width: 14),
                        Text(sheet.t(items[i].$2), style: sheet.type.titleSmall),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ), scroll: false);
  }

  Widget _content(BuildContext context, PageViewerState s) {
    if (s.loading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Shimmer(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Bone(width: 34, height: 34, radius: 17), SizedBox(width: 10), Bone(width: 140)]),
            const SizedBox(height: 22),
            for (var i = 0; i < 9; i++) ...[Bone(width: i % 4 == 3 ? 180 : null, height: 13), const SizedBox(height: 12)],
          ]),
        ),
      );
    }
    final page = s.page;
    if (page == null) {
      return ErrorState(
        message: context.t(s.failure?.messageKey ?? 'some_thing_went_wrong'),
        retryLabel: context.t('try_again'),
        onRetry: () => context.read<PageViewerCubit>().load(),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Meta(page: page),
      if (page.isText)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: RiseIn(
            delay: const Duration(milliseconds: 80),
            child: Card2(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: HtmlView(page.text ?? ''),
            ),
          ),
        )
      else if (page.isDrive)
        _DriveView(url: page.text ?? page.directUrl ?? '')
      else if (FileKind.of(page.type) == FileKind.image && (page.directUrl ?? page.downloadUrl) != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: PostContent(type: 'img', url: page.directUrl ?? page.downloadUrl, heroTag: 'page-${page.sId}'),
        )
      else
        _FileCard(page: page),
    ]);
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.page});
  final PageData page;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final lang = Localizations.localeOf(context).toLanguageTag();
    final who = page.lastEditBy?.name ?? page.creator;
    final when = page.lastEditDate ?? page.createDate;
    if (who == null && when == null) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
      child: Row(children: [
        Avatar(name: who, url: page.lastEditBy?.img, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: who ?? '', style: t.labelMedium!.copyWith(color: context.pal.ink)),
              TextSpan(text: '  ·  ${context.t(page.lastEditDate != null ? 'edited' : 'created')} ${friendlyDate(when, locale: lang, t: context.t)}'),
            ]),
            style: t.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if ((page.updatesCount ?? 0) > 0)
          Pill(label: context.tf('n_updates', {'n': page.updatesCount}), color: context.pal.gold, wash: context.pal.goldWash),
      ]),
    );
  }
}

class _BookmarkAction extends StatelessWidget {
  const _BookmarkAction({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return RoundIcon(
      tooltip: context.t(on ? 'remove_page_from_bookmarks' : 'add_page_to_bookmarks'),
      onTap: onTap,
      fill: on ? p.goldWash : null,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(on),
        tween: Tween(begin: on ? .5 : 1, end: 1),
        duration: Motion.calm,
        curve: Motion.pop,
        builder: (_, v, c) => Transform.scale(scale: v, child: c),
        child: ShuraIcon('bookmark', size: 19, color: on ? p.gold : p.ink),
      ),
    );
  }
}

class _DiscussionsPill extends StatelessWidget {
  const _DiscussionsPill({required this.count, required this.onTap});
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: p.isDark ? p.sunk : p.ink,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ShuraIcon('discussions', size: 20, color: p.isDark ? p.brand : const Color(0xFF7FE0AE)),
          const SizedBox(width: 10),
          Text(context.t('page_discussions'),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, height: 1.2, color: p.isDark ? p.ink : p.canvas)),
          AnimatedSize(
            duration: Motion.base,
            curve: Motion.land,
            child: count == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                      decoration: BoxDecoration(color: p.brand, borderRadius: BorderRadius.circular(99)),
                      child: Text('$count',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3)),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

class _FileCard extends StatefulWidget {
  const _FileCard({required this.page});
  final PageData page;

  @override
  State<_FileCard> createState() => _FileCardState();
}

class _FileCardState extends State<_FileCard> {
  double? _progress;

  Future<void> _open() async {
    final url = widget.page.downloadUrl ?? widget.page.directUrl;
    if (url == null) {
      Toast.show(context, context.t('could_not_open_file'), tone: ToastTone.error);
      return;
    }
    setState(() => _progress = 0);
    final ok = await downloadAndOpen(url, widget.page.name, onProgress: (v) => mounted ? setState(() => _progress = v) : null);
    if (!mounted) return;
    setState(() => _progress = null);
    if (!ok) Toast.show(context, context.t('could_not_open_file'), tone: ToastTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final kind = FileKind.of(widget.page.type);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: RiseIn(
        child: Card2(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(children: [
            PageGlyph(kind: kind, size: 88),
            const SizedBox(height: 18),
            Text(widget.page.name ?? '', textAlign: TextAlign.center, style: context.type.titleMedium),
            const SizedBox(height: 4),
            Text('${context.t(kind.labelKey)} · ${(widget.page.type ?? '').toUpperCase()}', style: context.type.bodySmall),
            const SizedBox(height: 18),
            Text(context.t('no_preview_available'), textAlign: TextAlign.center, style: context.type.bodySmall!.copyWith(color: p.inkFaint)),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: Motion.base,
              child: _progress == null
                  ? PrimaryButton(key: const ValueKey('btn'), label: context.t('open_file'), icon: Icons.download_rounded, onTap: _open)
                  : Column(key: const ValueKey('prog'), children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(value: _progress == 0 ? null : _progress, minHeight: 8, backgroundColor: p.sunk),
                      ),
                      const SizedBox(height: 8),
                      Text(context.t('downloading'), style: context.type.bodySmall),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Google Drive pages show their embed in a web view (as before).
class _DriveView extends StatefulWidget {
  const _DriveView({required this.url});
  final String url;

  @override
  State<_DriveView> createState() => _DriveViewState();
}

class _DriveViewState extends State<_DriveView> {
  WebViewController? _c;

  @override
  void initState() {
    super.initState();
    try {
      final html = '<html><head><meta name="viewport" content="width=device-width, initial-scale=1"></head>'
          '<body style="margin:0" dir="auto"><iframe style="width:100%;height:100vh;border:none" src="${widget.url}"></iframe></body></html>';
      _c = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadHtmlString(html);
    } catch (_) {
      _c = null; // No web view on this platform.
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (_c == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Card2(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const PageGlyph(kind: FileKind.drive, size: 72),
            const SizedBox(height: 14),
            Text(context.t('kind_drive'), style: context.type.titleMedium),
            const SizedBox(height: 14),
            SoftButton(
              label: context.t('open_in_browser'),
              icon: Icons.open_in_new_rounded,
              onTap: () => launchUrl(Uri.parse(widget.url), mode: LaunchMode.externalApplication),
            ),
          ]),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: MediaQuery.sizeOf(context).height * .66,
          color: p.surface,
          child: WebViewWidget(controller: _c!),
        ),
      ),
    );
  }
}

