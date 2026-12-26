import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/session_cubit.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/fade_switch.dart';
import '../../core/motion/rise_in.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/shura_date.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/composer.dart';
import '../../core/widgets/large_title.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/toast.dart';
import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import '../common/discussion_card.dart';
import '../common/like_button.dart';
import '../common/paged.dart';
import '../common/post_content.dart';
import 'replies_cubit.dart';

class RepliesPage extends StatelessWidget {
  const RepliesPage({super.key, required this.discussion, this.pageId, this.onCount});
  final Discussion discussion;
  final String? pageId;

  /// Told the new reply count whenever it changes.
  final ValueChanged<int>? onCount;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RepliesCubit(sl<DiscussionRepository>(), discussion, pageId: pageId)..load(),
      child: BlocListener<RepliesCubit, Paged<Reply>>(
        listenWhen: (a, b) => !b.loading && a.items.length != b.items.length,
        listener: (_, s) => onCount?.call(s.items.length),
        child: _View(discussion: discussion),
      ),
    );
  }
}

class _View extends StatefulWidget {
  const _View({required this.discussion});
  final Discussion discussion;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 620), curve: const Cubic(.16, 1, .3, 1));
    });
  }

  Future<void> _attach() async {
    final res = await FilePicker.pickFiles(type: FileType.any);
    final path = res.isEmpty ? null : res.first.path;
    if (path == null || !mounted) return;
    Toast.show(context, context.t('uploading'));
    final ok = await context.read<RepliesCubit>().attach(path);
    if (!mounted) return;
    Toast.show(context, context.t(ok ? 'send_attachment_successfully' : 'error_in_sending_attachment'), tone: ok ? ToastTone.success : ToastTone.error);
    if (ok) _toEnd();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<RepliesCubit>().state;
    final d = widget.discussion;
    final me = context.select((SessionCubit c) => c.state.user?.userId);
    return Scaffold(
      backgroundColor: p.canvas,
      body: Column(children: [
        Expanded(
          child: CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              LargeTitleBar(title: context.t('replies_page'), subtitle: d.pageName, showBack: true),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: DiscussionCard(discussion: d, onOpen: () {}, maxLines: null),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 4),
                  child: Row(children: [
                    Expanded(child: Divider(color: p.line)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(context.tf('n_replies', {'n': s.loading ? d.repliesCount : s.items.length}), style: context.type.labelSmall),
                    ),
                    Expanded(child: Divider(color: p.line)),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: FadeSwitch(
                  child: KeyedSubtree(
                    key: ValueKey('${s.loading}-${s.items.isEmpty}-${s.failure != null}'),
                    child: _replies(context, s, me),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 18)),
            ],
          ),
        ),
        Composer(
          hint: context.t('reply_field'),
          enabled: !d.isLocked,
          lockedLabel: context.t('discussion_is_locked'),
          onAttach: _attach,
          onSend: (text) async {
            final ok = await context.read<RepliesCubit>().send(text);
            if (!context.mounted) return ok;
            if (ok) {
              _toEnd();
            } else {
              Toast.show(context, context.t('error_in_sending_replay'), tone: ToastTone.error);
            }
            return ok;
          },
        ),
      ]),
    );
  }

  Widget _replies(BuildContext context, Paged<Reply> s, String? me) {
    if (s.loading) return const Padding(padding: EdgeInsets.only(top: 8), child: SkeletonList(count: 3));
    if (s.failure != null && s.items.isEmpty) {
      return ErrorState(
        message: context.t(s.failure!.messageKey),
        retryLabel: context.t('try_again'),
        onRetry: () => context.read<RepliesCubit>().load(),
      );
    }
    if (s.items.isEmpty) return EmptyState(title: context.t('no_replies_yet'), message: context.t('be_first_reply'));
    return Column(children: [
      for (var i = 0; i < s.items.length; i++)
        RiseIn.index(i, child: _ReplyBubble(reply: s.items[i], mine: me != null && s.items[i].memberId == me)),
    ]);
  }
}

class _ReplyBubble extends StatelessWidget {
  const _ReplyBubble({required this.reply, required this.mine});
  final Reply reply;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final lang = Localizations.localeOf(context).toLanguageTag();
    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: mine ? p.brandWash : p.surface,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(20),
          topEnd: const Radius.circular(20),
          bottomStart: Radius.circular(mine ? 20 : 6),
          bottomEnd: Radius.circular(mine ? 6 : 20),
        ),
        border: Border.all(color: mine ? p.brand.withValues(alpha: .18) : p.line.withValues(alpha: .8), width: .8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Flexible(child: Text(reply.writer ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: t.labelMedium!.copyWith(color: p.ink))),
          const SizedBox(width: 8),
          Text(friendlyDate(reply.date, locale: lang, t: context.t), style: t.bodySmall!.copyWith(fontSize: 11.5)),
        ]),
        const SizedBox(height: 4),
        PostContent(type: reply.type, content: reply.content, url: reply.url, fileName: reply.fileName, size: reply.size, heroTag: 'reply-${reply.id}'),
      ]),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (mine) const SizedBox(width: 44) else ...[Padding(padding: const EdgeInsets.only(top: 2), child: Avatar(name: reply.writer, url: reply.writerImg, size: 32)), const SizedBox(width: 8)],
        Expanded(
          child: Column(crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            bubble,
            const SizedBox(height: 6),
            LikeButton(
              liked: reply.likedByMe,
              count: reply.likeCount,
              onTap: () async {
                final ok = await context.read<RepliesCubit>().like(reply);
                if (!ok && context.mounted) Toast.show(context, context.t('some_thing_went_wrong'), tone: ToastTone.error);
              },
            ),
          ]),
        ),
        if (!mine) const SizedBox(width: 20),
      ]),
    );
  }
}
