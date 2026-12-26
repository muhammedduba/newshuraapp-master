import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSliverRefreshControl;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/fade_switch.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/segmented.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/discussion_card.dart';
import '../common/paged.dart';
import '../page_viewer/page_viewer_page.dart';
import '../replies/replies_page.dart';
import '../shell/me_sheet.dart';
import 'dashboard_cubit.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(sl<DiscussionRepository>())..refresh(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final cubit = context.read<DashboardCubit>();
    final state = context.watch<DashboardCubit>().state;
    final ws = context.select((SessionCubit c) => c.state.workspace);
    final list = state.current;
    final mentions = ws?.newMention ?? 0;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 100;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) cubit.more();
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          LargeTitleBar(
            title: context.t('dashboard'),
            subtitle: ws?.name,
            actions: const [MeButton()],
            bottomHeight: 56,
            bottom: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Segmented(
                labels: [for (final f in DashboardFilter.values) context.t(f.labelKey)],
                badges: [0, 0, mentions],
                index: state.filter.index,
                onChanged: (i) => cubit.select(DashboardFilter.values[i]),
              ),
            ),
          ),
          CupertinoSliverRefreshControl(onRefresh: cubit.refresh),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(
            child: FadeSwitch(
              child: KeyedSubtree(
                key: ValueKey('${state.filter}-${list.loading}-${list.items.isEmpty}-${list.failure != null}'),
                child: _body(context, state.filter, list),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: bottomPad,
              child: list.loadingMore
                  ? Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.2, color: p.brand))))
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, DashboardFilter filter, Paged<Discussion> l) {
    if (l.loading) return const SkeletonList(count: 4, tall: true);
    if (l.failure != null && l.items.isEmpty) {
      return ErrorState(
        message: context.t(l.failure!.messageKey),
        retryLabel: context.t('try_again'),
        onRetry: () => context.read<DashboardCubit>().refresh(),
      );
    }
    final items = l.items;
    if (items.isEmpty) {
      return EmptyState(
        title: context.t(filter == DashboardFilter.mentions ? 'not_found_any_mentions' : 'no_discussions_found'),
        message: context.t('dashboard_empty_hint'),
      );
    }
    return Column(children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: RiseIn.index(
            i,
            child: DiscussionCard(
              discussion: items[i],
              showPage: true,
              maxLines: 5,
              onPage: items[i].pageId == null
                  ? null
                  : () => pushPage(context, PageViewerPage(pageId: items[i].pageId!, name: items[i].pageName)),
              onOpen: () {
                final cubit = context.read<DashboardCubit>();
                pushPage(context, RepliesPage(discussion: items[i], onCount: (n) => cubit.bumpReplies(items[i].sId ?? '', n)));
              },
            ),
          ),
        ),
    ]);
  }
}
