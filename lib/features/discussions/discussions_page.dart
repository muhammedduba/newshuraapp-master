import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSliverRefreshControl;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/fade_switch.dart';
import '../../core/motion/press.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/composer.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/toast.dart';
import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/discussion_card.dart';
import '../common/paged.dart';
import '../files/files_page.dart';
import '../replies/replies_page.dart';
import 'discussions_cubit.dart';

class DiscussionsPage extends StatelessWidget {
  const DiscussionsPage({super.key, required this.pageId, this.pageName});
  final String pageId;
  final String? pageName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscussionsCubit(sl<DiscussionRepository>(), pageId)..load(),
      child: _View(pageName: pageName),
    );
  }
}

class _View extends StatelessWidget {
  const _View({this.pageName});
  final String? pageName;

  Future<void> _attach(BuildContext context) async {
    final res = await FilePicker.pickFiles(type: FileType.any);
    final path = res.isEmpty ? null : res.first.path;
    if (path == null || !context.mounted) return;
    Toast.show(context, context.t('uploading'));
    final ok = await context.read<DiscussionsCubit>().attach(path);
    if (context.mounted) {
      Toast.show(context, context.t(ok ? 'send_attachment_successfully' : 'error_in_sending_attachment'),
          tone: ok ? ToastTone.success : ToastTone.error);
    }
  }

  void _actions(BuildContext context, Discussion d) {
    final cubit = context.read<DiscussionsCubit>();
    final p = context.pal;
    final items = <(String, String, Future<void> Function())>[
      (
        'move',
        'move_button',
        () async {
          final to = await pickPage(context);
          if (to == null || !context.mounted) return;
          final ok = await cubit.move(d, to);
          if (context.mounted) {
            Toast.show(context, context.t(ok ? 'moving_done_successfully' : 'some_thing_went_wrong'),
                tone: ok ? ToastTone.success : ToastTone.error);
          }
        }
      ),
      (
        d.isLocked ? 'archive' : 'lock',
        d.isLocked ? 'archive' : 'lock_button',
        () async {
          final ok = await cubit.advanceState(d);
          if (context.mounted) {
            Toast.show(context, context.t(ok ? (d.isLocked ? 'discussion_archived' : 'discussion_locked') : 'some_thing_went_wrong'),
                tone: ok ? ToastTone.success : ToastTone.error);
          }
        }
      ),
    ];
    showSheet(context, (sheet) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
              const SizedBox(height: 14),
              Text(sheet.t('discussion'), style: sheet.type.labelSmall),
              const SizedBox(height: 4),
              for (var i = 0; i < items.length; i++)
                RiseIn.index(
                  i,
                  stepMs: 40,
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
                        ShuraIcon(items[i].$1, size: 21, color: p.inkSoft),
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

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final cubit = context.read<DiscussionsCubit>();
    final s = context.watch<DiscussionsCubit>().state;
    return Scaffold(
      backgroundColor: p.canvas,
      body: Column(children: [
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              LargeTitleBar(title: context.t('discussions_title'), subtitle: pageName, showBack: true),
              CupertinoSliverRefreshControl(onRefresh: cubit.load),
              const SliverToBoxAdapter(child: SizedBox(height: 6)),
              SliverToBoxAdapter(
                child: FadeSwitch(
                  child: KeyedSubtree(
                    key: ValueKey('${s.loading}-${s.items.isEmpty}-${s.failure != null}'),
                    child: _list(context, s),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
        Composer(
          hint: context.t('start_discussion'),
          onAttach: () => _attach(context),
          onSend: (text) async {
            final ok = await cubit.add(text);
            if (!ok && context.mounted) Toast.show(context, context.t('some_thing_went_wrong'), tone: ToastTone.error);
            return ok;
          },
        ),
      ]),
    );
  }

  Widget _list(BuildContext context, Paged<Discussion> s) {
    if (s.loading) return const SkeletonList(count: 4, tall: true);
    if (s.failure != null && s.items.isEmpty) {
      return ErrorState(
        message: context.t(s.failure!.messageKey),
        retryLabel: context.t('try_again'),
        onRetry: () => context.read<DiscussionsCubit>().load(),
      );
    }
    if (s.items.isEmpty) {
      return EmptyState(title: context.t('no_discussions_found'), message: context.t('start_discussion_hint'));
    }
    return Column(children: [
      for (var i = 0; i < s.items.length; i++)
        Padding(
          key: ValueKey(s.items[i].sId),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: RiseIn.index(
            i,
            child: DiscussionCard(
              discussion: s.items[i],
              onMore: () => _actions(context, s.items[i]),
              onOpen: () {
                final cubit = context.read<DiscussionsCubit>();
                pushPage(
                  context,
                  RepliesPage(discussion: s.items[i], pageId: cubit.pageId, onCount: (n) => cubit.repliesChanged(s.items[i].sId ?? '', n)),
                );
              },
            ),
          ),
        ),
    ]);
  }
}
