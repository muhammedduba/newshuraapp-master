import 'package:material_ui/material_ui.dart';

import '../../core/motion/press.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/file_kind.dart';
import '../../core/widgets/page_glyph.dart';

/// A folder or page row inside a grouped list.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.kind,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.chevron = true,
    this.locked = false,
  });

  final FileKind kind;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool chevron;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      scale: .98,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(children: [
          PageGlyph(kind: kind, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.titleSmall)),
                if (locked) ...[const SizedBox(width: 6), ShuraIcon('private-folder', size: 14, color: p.inkFaint)],
              ]),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
            ]),
          ),
          ?trailing,
          if (chevron)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                  color: p.inkFaint, size: 22),
            ),
        ]),
      ),
    );
  }
}

/// White rounded group holding tiles with hairlines between them.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children, this.margin = const EdgeInsets.symmetric(horizontal: 16)});
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line.withValues(alpha: .75), width: .8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: .6, thickness: .6, indent: 68, color: p.line.withValues(alpha: .8)),
          children[i],
        ],
      ]),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
      child: Row(children: [
        Expanded(child: Text(text.toUpperCase(), style: context.type.labelSmall)),
        ?trailing,
      ]),
    );
  }
}
