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
import '../../core/utils/html_text.dart';
import '../../core/utils/shura_date.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/activity.dart';
import '../../data/repositories/activity_repository.dart';
import '../common/paged.dart';
import '../page_viewer/page_viewer_page.dart';
import '../shell/me_sheet.dart';
import 'activity_cubit.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActivityCubit(sl<ActivityRepository>())..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActivityCubit>();
    final s = context.watch<ActivityCubit>().state;
    final mentions = s.items.fold<int>(0, (a, g) => a + g.mentionsCount);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) cubit.more();
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          LargeTitleBar(
            title: context.t('activity'),
            subtitle: s.loading ? null : (mentions > 0 ? context.tf('n_mentions', {'n': mentions}) : context.t('activity_subtitle')),
            actions: const [MeButton()],
          ),
          CupertinoSliverRefreshControl(onRefresh: cubit.load),
          const SliverToBoxAdapter(child: SizedBox(height: 4)),
          SliverToBoxAdapter(
            child: FadeSwitch(
              child: KeyedSubtree(
                key: ValueKey('${s.loading}-${s.items.isEmpty}-${s.failure != null}'),
                child: _body(context, s),
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 110)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, Paged<ActivityGroup> s) {
    if (s.loading) return const SkeletonList(count: 4, tall: true);
    if (s.failure != null && s.items.isEmpty) {
      return ErrorState(message: context.t(s.failure!.messageKey), retryLabel: context.t('try_again'), onRetry: () => context.read<ActivityCubit>().load());
    }
    if (s.items.isEmpty) return EmptyState(title: context.t('no_activity'), message: context.t('no_activity_hint'));
    return Column(children: [
      for (var i = 0; i < s.items.length; i++)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: RiseIn.index(i, child: _GroupCard(group: s.items[i])),
        ),
    ]);
  }
}

class _GroupCard extends StatefulWidget {
  const _GroupCard({required this.group});
  final ActivityGroup group;

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final g = widget.group;
    final kind = g.type == 'f' ? FileKind.folder : FileKind.of(g.type ?? 'text');
    final events = _open ? g.events : g.events.take(3).toList();
    final more = g.events.length - 3;
    void open() {
      final id = g.sId ?? (g.events.isNotEmpty ? g.events.first.pageId : null);
      if (id != null) pushPage(context, PageViewerPage(pageId: id, name: g.name));
    }

    return Card2(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onTap: open,
          scale: .98,
          child: Row(children: [
            PageGlyph(kind: kind, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Text(g.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleSmall)),
            if (g.mentionsCount > 0) ...[
              Pill(label: '@ ${g.mentionsCount}', color: p.rose, wash: p.roseWash),
              const SizedBox(width: 6),
            ],
            if (g.yellowCount > 0) ...[
              Pill(label: '${g.yellowCount}', color: p.gold, wash: p.goldWash, icon: const Icon(Icons.edit_rounded)),
              const SizedBox(width: 6),
            ],
            if (g.greenCount > 0) Pill(label: '${g.greenCount}', color: p.brand, wash: p.brandWash, icon: const Icon(Icons.forum_rounded)),
          ]),
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: Motion.calm,
          curve: Motion.glide,
          alignment: Alignment.topCenter,
          child: Column(children: [for (final e in events) _EventRow(event: e, onTap: open)]),
        ),
        if (more > 0)
          Pressable(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(_open ? context.t('show_less') : context.tf('show_n_more', {'n': more}),
                    style: t.labelMedium!.copyWith(color: p.isDark ? p.brand : p.brandDeep)),
                AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: Motion.base,
                  curve: Motion.land,
                  child: Icon(Icons.expand_more_rounded, size: 18, color: p.isDark ? p.brand : p.brandDeep),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.onTap});
  final ActivityEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final lang = Localizations.localeOf(context).toLanguageTag();
    final text = htmlToText(event.eventText);
    final dot = event.isMention ? p.rose : (event.isUpdate ? p.gold : p.brand);
    return Pressable(
      onTap: onTap,
      scale: .985,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(clipBehavior: Clip.none, children: [
            Avatar(name: event.memberName, size: 30),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle, border: Border.all(color: p.surface, width: 2)),
              ),
            ),
          ]),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(
                TextSpan(children: [
                  if (event.memberName != null && !text.startsWith(event.memberName!))
                    TextSpan(text: '${event.memberName} ', style: t.labelMedium!.copyWith(color: p.ink)),
                  TextSpan(text: text),
                ]),
                style: t.bodySmall!.copyWith(color: p.inkSoft, fontSize: 13),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              Text(friendlyDate(event.date, locale: lang, t: context.t), style: t.labelSmall),
            ]),
          ),
          if (event.status == '0' || event.status == 'new')
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(width: 7, height: 7, decoration: BoxDecoration(color: p.brand, shape: BoxShape.circle)),
            ),
        ]),
      ),
    );
  }
}
