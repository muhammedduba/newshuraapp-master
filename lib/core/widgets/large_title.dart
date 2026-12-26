import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../motion/press.dart';
import '../theme/palette.dart';

/// iOS-style large title that folds into a slim frosted bar as you scroll.
class LargeTitleBar extends StatelessWidget {
  const LargeTitleBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.bottomHeight = 0,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final double bottomHeight;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _Delegate(
        top: top,
        title: title,
        subtitle: subtitle,
        leading: leading ?? (showBack ? const BackChevron() : null),
        actions: actions,
        bottom: bottom,
        bottomHeight: bottomHeight,
        scale: MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4),
      ),
    );
  }
}

class _Delegate extends SliverPersistentHeaderDelegate {
  _Delegate({
    required this.top,
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.actions,
    required this.bottom,
    required this.bottomHeight,
    required this.scale,
  });

  final double scale;
  final double top;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final double bottomHeight;

  static const _bar = 54.0;
  double get _large => (subtitle == null ? 58.0 : 80.0) * scale;

  @override
  double get minExtent => top + _bar + bottomHeight;

  @override
  double get maxExtent => top + _bar + _large + bottomHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final p = context.pal;
    final range = maxExtent - minExtent;
    final t = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final big = 1 - Curves.easeOut.transform(math.min(1, t * 1.6));
    final small = Curves.easeIn.transform(((t - .55) / .45).clamp(0, 1));
    final frost = (t * 1.4).clamp(0.0, 1.0);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22 * frost, sigmaY: 22 * frost),
        child: Container(
          decoration: BoxDecoration(
            color: Color.lerp(p.canvas, p.canvas.withValues(alpha: .82), frost),
            border: Border(
              bottom: BorderSide(color: p.line.withValues(alpha: frost * .9), width: .6),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: top,
                left: 0,
                right: 0,
                height: _bar,
                child: NavigationToolbar(
                  leading: leading == null ? null : Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: leading),
                  middle: Opacity(
                    opacity: small,
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - small)),
                      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.titleMedium),
                    ),
                  ),
                  trailing: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [for (final a in actions) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: a)],
                    ),
                  ),
                  middleSpacing: 12,
                ),
              ),
              Positioned(
                top: top + _bar,
                left: 0,
                right: 0,
                bottom: bottomHeight,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: AlignmentDirectional.bottomStart,
                    maxHeight: double.infinity,
                    minHeight: 0,
                    child: Opacity(
                      opacity: big,
                      child: Transform.translate(
                        offset: Offset(0, -10 * (1 - big)),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
                          child: Align(
                            alignment: AlignmentDirectional.bottomStart,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.displaySmall),
                                if (subtitle != null)
                                  Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (bottom != null) Positioned(left: 0, right: 0, bottom: 0, height: bottomHeight, child: bottom!),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _Delegate old) =>
      old.title != title ||
      old.subtitle != subtitle ||
      old.top != top ||
      old.scale != scale ||
      old.actions != actions ||
      old.bottom != bottom;
}

/// Chevron back button that follows the reading direction.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      scale: .88,
      semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.surface.withValues(alpha: .9),
          shape: BoxShape.circle,
          border: Border.all(color: p.line, width: .8),
        ),
        child: Icon(
          Directionality.of(context) == TextDirection.rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
          color: p.ink,
          size: 26,
        ),
      ),
    );
  }
}
