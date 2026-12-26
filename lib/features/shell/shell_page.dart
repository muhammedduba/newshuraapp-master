import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/deep_links.dart';
import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/routes.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/surfaces.dart';
import '../activity/activity_page.dart';
import '../dashboard/dashboard_page.dart';
import '../files/files_page.dart';
import '../page_viewer/page_viewer_page.dart';
import '../saved/saved_page.dart';

/// Signed-in home: four tabs under a floating frosted bar.
class ShellPage extends StatefulWidget {
  const ShellPage({super.key, this.initialTab = 0});
  final int initialTab;

  /// Lets a tab switch to another tab (e.g. empty states).
  static void goTo(BuildContext context, int index) => context.findAncestorStateOfType<_ShellPageState>()?._select(index);

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _Tab {
  const _Tab(this.icon, this.labelKey);
  final String icon;
  final String labelKey;
}

const _tabs = [
  _Tab('ic_dashboard', 'dashboard'),
  _Tab('files', 'files'),
  _Tab('show-notifications', 'activity'),
  _Tab('bookmarks', 'saved'),
];

class _ShellPageState extends State<ShellPage> with TickerProviderStateMixin {
  late int _index = widget.initialTab;
  final _built = <int>{};
  late final List<AnimationController> _fades = [
    for (var i = 0; i < _tabs.length; i++)
      AnimationController(vsync: this, duration: Motion.calm, value: i == widget.initialTab ? 1 : 0),
  ];
  final _links = sl<DeepLinks>();

  @override
  void initState() {
    super.initState();
    _built.add(_index);
    _links.pending.addListener(_openLink);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLink());
  }

  @override
  void dispose() {
    _links.pending.removeListener(_openLink);
    for (final c in _fades) {
      c.dispose();
    }
    super.dispose();
  }

  void _select(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _fades[_index].animateTo(0, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
      _index = i;
      _built.add(i);
      _fades[i].animateTo(1, curve: Motion.glide);
    });
  }

  Future<void> _openLink() async {
    if (!mounted || _links.pending.value == null) return;
    final link = _links.take();
    final session = context.read<SessionCubit>();
    switch (link) {
      case FolderLink(:final folderId):
        _select(1);
        if (folderId.isNotEmpty) await pushPage(context, FilesPage(folderId: folderId));
      case PageLink(:final pageId, :final wsId):
        if (wsId != null && wsId.isNotEmpty && wsId != session.state.workspaceId) {
          // Re-post after the workspace switch rebuilds the shell.
          await session.switchWorkspace(wsId);
          _links.pending.value = link;
          return;
        }
        await pushPage(context, PageViewerPage(pageId: pageId));
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.canvas,
      extendBody: true,
      body: Stack(children: [
        for (var i = 0; i < _tabs.length; i++)
          if (_built.contains(i))
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _fades[i],
                builder: (context, child) {
                  final v = _fades[i].value;
                  return IgnorePointer(
                    ignoring: i != _index,
                    child: TickerMode(
                      enabled: v > 0,
                      child: Opacity(
                        opacity: v,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - v)),
                          child: Transform.scale(scale: .985 + .015 * v, child: child),
                        ),
                      ),
                    ),
                  );
                },
                child: Visibility(
                  visible: true,
                  maintainState: true,
                  child: switch (i) {
                    0 => const DashboardPage(),
                    1 => const FilesPage(isTab: true),
                    2 => const ActivityPage(),
                    _ => const SavedPage(),
                  },
                ),
              ),
            ),
      ]),
      bottomNavigationBar: _TabBar(index: _index, onTap: _select),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, bottom > 0 ? bottom : 14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: p.isDark ? .5 : .1), blurRadius: 30, offset: const Offset(0, 12))],
        ),
        child: Glass(
          radius: 30,
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: 58,
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth / _tabs.length;
              final rtl = context.isRtl;
              final x = rtl ? c.maxWidth - w * (index + 1) : w * index;
              return Stack(children: [
                AnimatedPositioned(
                  duration: Motion.calm,
                  curve: Motion.land,
                  left: x,
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: Container(
                    decoration: BoxDecoration(color: p.brandWash, borderRadius: BorderRadius.circular(24)),
                  ),
                ),
                Row(children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        label: context.t(_tabs[i].labelKey),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(i),
                          child: _TabItem(tab: _tabs[i], active: i == index),
                        ),
                      ),
                    ),
                ]),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.active});
  final _Tab tab;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final color = active ? (p.isDark ? p.brand : p.brandDeep) : p.inkFaint;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: active ? 1 : 0),
      duration: Motion.calm,
      curve: Motion.land,
      builder: (context, v, _) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Transform.translate(
          offset: Offset(0, -1.5 * v),
          child: Transform.scale(scale: 1 + .08 * v, child: ShuraIcon(tab.icon, size: 22, color: color)),
        ),
        const SizedBox(height: 3),
        Text(
          context.t(tab.labelKey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11, height: 1.1, fontWeight: active ? FontWeight.w700 : FontWeight.w600, color: color),
        ),
      ]),
    );
  }
}
