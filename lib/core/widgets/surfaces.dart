import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../motion/press.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

/// Frosted panel, used for floating bars.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 28, this.padding, this.strength = 1});
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24 * strength, sigmaY: 24 * strength),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: p.surface.withValues(alpha: p.isDark ? .72 : .78),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: p.line.withValues(alpha: .7), width: .8),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// White card with a hairline and a very soft shadow; springs on press.
class Card2 extends StatelessWidget {
  const Card2({super.key, required this.child, this.onTap, this.onLongPress, this.padding = const EdgeInsets.all(16), this.radius = Radii.card, this.color});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.line.withValues(alpha: p.isDark ? .9 : .75), width: .8),
        boxShadow: p.isDark
            ? null
            : [BoxShadow(color: p.shadow.withValues(alpha: .045), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: child,
    );
    if (onTap == null && onLongPress == null) return box;
    return Pressable(onTap: onTap, onLongPress: onLongPress, scale: .975, child: box);
  }
}

/// Small rounded label.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.color, this.wash, this.icon});
  final String label;
  final Color? color;
  final Color? wash;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = color ?? p.inkSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: wash ?? p.sunk, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[IconTheme(data: IconThemeData(color: c, size: 13), child: icon!), const SizedBox(width: 4)],
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700, color: c, height: 1.3)),
      ]),
    );
  }
}

/// Round icon button with a soft fill.
class RoundIcon extends StatelessWidget {
  const RoundIcon({super.key, required this.child, this.onTap, this.size = 40, this.fill, this.tooltip});
  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color? fill;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget w = Pressable(
      onTap: onTap,
      scale: .9,
      semanticLabel: tooltip,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: fill ?? p.sunk, shape: BoxShape.circle),
        child: IconTheme(data: IconThemeData(color: p.ink, size: size * .5), child: child),
      ),
    );
    if (tooltip != null) w = Tooltip(message: tooltip!, child: w);
    return w;
  }
}
