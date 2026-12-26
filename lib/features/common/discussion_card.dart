import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/file_kind.dart';
import '../../core/utils/shura_date.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/surfaces.dart';
import '../../core/widgets/toast.dart';
import '../../data/models/discussion.dart';
import '../../data/repositories/discussion_repository.dart';
import 'like_button.dart';
import 'post_content.dart';

/// One discussion: who wrote it, what it says, likes and replies.
class DiscussionCard extends StatefulWidget {
  const DiscussionCard({
    super.key,
    required this.discussion,
    required this.onOpen,
    this.onPage,
    this.onMore,
    this.showPage = false,
    this.maxLines = 6,
  });

  final Discussion discussion;
  final VoidCallback onOpen;
  final VoidCallback? onPage;
  final VoidCallback? onMore;
  final bool showPage;
  final int? maxLines;

  @override
  State<DiscussionCard> createState() => _DiscussionCardState();
}

class _DiscussionCardState extends State<DiscussionCard> {
  late bool _liked = widget.discussion.likedByMe;
  late int _likes = widget.discussion.likeCount;

  @override
  void didUpdateWidget(covariant DiscussionCard old) {
    super.didUpdateWidget(old);
    if (old.discussion.sId != widget.discussion.sId ||
        old.discussion.likeCount != widget.discussion.likeCount ||
        old.discussion.likedByMe != widget.discussion.likedByMe) {
      _liked = widget.discussion.likedByMe;
      _likes = widget.discussion.likeCount;
    }
  }

  Future<void> _like() async {
    final id = widget.discussion.sId;
    if (id == null) return;
    final was = (_liked, _likes);
    setState(() {
      _liked = !_liked;
      _likes += _liked ? 1 : -1;
    });
    try {
      await sl<DiscussionRepository>().like(id, type: 'comment');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _liked = was.$1;
        _likes = was.$2;
      });
      Toast.show(context, context.t('some_thing_went_wrong'), tone: ToastTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.discussion;
    final p = context.pal;
    final t = context.type;
    final lang = Localizations.localeOf(context).toLanguageTag();
    final fresh = d.newEvent > 0 || d.unread > 0;

    return Card2(
      onTap: widget.onOpen,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (widget.showPage && (d.pageName ?? '').isNotEmpty) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Pressable(
              onTap: widget.onPage,
              scale: .96,
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 10, 4),
                decoration: BoxDecoration(color: p.brandWash.withValues(alpha: .7), borderRadius: BorderRadius.circular(99)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const PageGlyph(kind: FileKind.shura, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(d.pageName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelMedium!.copyWith(color: p.isDark ? p.brand : p.brandDeep)),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(children: [
          Avatar(name: d.writer, url: d.writerImg, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(d.writer ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall)),
                if (fresh) ...[
                  const SizedBox(width: 6),
                  Container(width: 7, height: 7, decoration: BoxDecoration(color: p.brand, shape: BoxShape.circle)),
                ],
              ]),
              Text(friendlyDate(d.lastOpenDate, locale: lang, t: context.t), style: t.bodySmall),
            ]),
          ),
          if (d.isLocked)
            Pill(label: context.t('locked'), color: p.gold, wash: p.goldWash, icon: const Icon(Icons.lock_rounded)),
          if (widget.onMore != null)
            Pressable(
              onTap: widget.onMore,
              scale: .85,
              child: Padding(padding: const EdgeInsets.all(6), child: Icon(Icons.more_horiz_rounded, color: p.inkFaint)),
            ),
        ]),
        const SizedBox(height: 10),
        PostContent(
          type: d.type,
          content: d.content,
          url: d.url,
          fileName: d.fileName,
          size: d.size,
          maxLines: widget.maxLines,
          heroTag: 'disc-${d.sId}',
        ),
        const SizedBox(height: 12),
        Row(children: [
          LikeButton(liked: _liked, count: _likes, onTap: _like),
          const SizedBox(width: 8),
          Pressable(
            onTap: widget.onOpen,
            scale: .94,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                ShuraIcon('comment', size: 16, color: p.inkSoft),
                const SizedBox(width: 6),
                Text(
                  d.repliesCount == 0 ? context.t(d.isLocked ? 'view' : 'reply') : context.tf('n_replies', {'n': d.repliesCount}),
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.inkSoft, height: 1.2),
                ),
              ]),
            ),
          ),
          const Spacer(),
          AvatarStack(people: [for (final r in d.replyOverview) (name: r.writer, url: r.writerImg)], size: 22),
        ]),
        if (d.newReplies.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(color: p.canvas, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final r in d.newReplies.take(2))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Avatar(name: r.writer, url: r.writerImg, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${r.writer ?? ''}  ', style: t.labelMedium!.copyWith(color: p.ink)),
                          TextSpan(text: r.isText ? (r.content ?? '') : (r.fileName ?? context.t('attachment'))),
                        ]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall!.copyWith(color: p.inkSoft),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ],
      ]),
    );
  }
}
