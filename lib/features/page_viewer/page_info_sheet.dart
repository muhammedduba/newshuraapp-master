import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../core/l10n/strings.dart';
import '../../core/motion/fade_switch.dart';
import '../../core/motion/rise_in.dart';
import '../../core/motion/routes.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/shura_date.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/page.dart';
import '../../data/repositories/files_repository.dart';

Future<void> showPageInfo(BuildContext context, String pageId, String? name) =>
    showSheet(context, (_) => PageInfoSheet(pageId: pageId, name: name));

class PageInfoSheet extends StatefulWidget {
  const PageInfoSheet({super.key, required this.pageId, this.name});
  final String pageId;
  final String? name;

  @override
  State<PageInfoSheet> createState() => _PageInfoSheetState();
}

class _PageInfoSheetState extends State<PageInfoSheet> {
  late final Future<PageInfo> _info = sl<FilesRepository>().info(widget.pageId);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: 18),
          Text(context.t('page_info'), style: t.labelSmall),
          const SizedBox(height: 4),
          Text(widget.name ?? '', style: t.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          FutureBuilder<PageInfo>(
            future: _info,
            builder: (context, snap) => FadeSwitch(
              child: snap.hasData
                  ? _Body(key: const ValueKey('info'), info: snap.data!)
                  : snap.hasError
                      ? Padding(
                          key: const ValueKey('err'),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(context.t('some_thing_went_wrong'), textAlign: TextAlign.center, style: t.bodySmall),
                        )
                      : const Shimmer(
                          key: ValueKey('wait'),
                          child: Column(children: [Bone(height: 74, radius: 18), SizedBox(height: 10), Bone(height: 74, radius: 18)]),
                        ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({super.key, required this.info});
  final PageInfo info;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = context.type;
    final lang = Localizations.localeOf(context).toLanguageTag();
    final stats = [
      ('views', info.views, Icons.visibility_outlined),
      ('word_count_title', info.wordCount, Icons.notes_rounded),
      ('edits_title', info.edits, Icons.edit_outlined),
      ('discussions_title', info.discussions, Icons.forum_outlined),
      ('replies_page', info.replies, Icons.reply_rounded),
      ('attachments_title', info.attachments, Icons.attach_file_rounded),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.12,
        children: [
          for (var i = 0; i < stats.length; i++)
            RiseIn.index(
              i,
              stepMs: 40,
              distance: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Icon(stats[i].$3, size: 18, color: p.brand),
                  Text('${stats[i].$2 ?? 0}', style: t.headlineSmall),
                  Text(context.t(stats[i].$1), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                ]),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      if (info.creator != null)
        Row(children: [
          Avatar(name: info.creator!.name, url: info.creator!.img, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(info.creator!.name ?? '', style: t.titleSmall),
              Text(
                '${context.t('creation_title')} · ${friendlyDate(info.creationDate, locale: lang, t: context.t)}',
                style: t.bodySmall,
              ),
            ]),
          ),
          if (info.locked) Pill(label: context.t('locked'), color: p.gold, wash: p.goldWash),
          if (info.archived) ...[const SizedBox(width: 6), Pill(label: context.t('archive'), color: p.inkSoft)],
        ]),
      if (info.participants.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(context.t('participants_title').toUpperCase(), style: t.labelSmall),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final m in info.participants)
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
              decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Avatar(name: m.name, url: m.img, size: 26),
                const SizedBox(width: 8),
                Text(m.name ?? '', style: t.labelMedium!.copyWith(color: p.ink)),
              ]),
            ),
        ]),
      ],
    ]);
  }
}
