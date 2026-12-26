import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/springs.dart';

/// The Shura mark: three pen nibs meeting at one point (a council).
/// [spread] 0 = folded into one nib, 1 = the logo.
class ShuraMark extends StatelessWidget {
  const ShuraMark({super.key, this.size = 64, this.spread = 1, this.color});

  final double size;
  final double spread;
  final Color? color;

  static const asset = 'assets/shura_icons/Shura Logo-09.svg';

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    Widget nib(double angle, double scale) => Transform.rotate(
          angle: angle,
          alignment: const Alignment(0, .9),
          child: Transform.scale(
            scale: scale,
            alignment: const Alignment(0, .9),
            child: SvgPicture.asset(asset, width: size, height: size, colorFilter: ColorFilter.mode(c, BlendMode.srcIn)),
          ),
        );
    final a = 62 * math.pi / 180 * spread;
    return SizedBox(
      width: size * 1.7,
      height: size,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        Opacity(opacity: spread.clamp(0, 1), child: nib(-a, .88)),
        Opacity(opacity: spread.clamp(0, 1), child: nib(a, .88)),
        nib(0, 1),
      ]),
    );
  }
}

/// The mark unfolding once, then breathing very slowly.
class ShuraMarkIntro extends StatefulWidget {
  const ShuraMarkIntro({super.key, this.size = 64, this.color, this.breathe = true});
  final double size;
  final Color? color;
  final bool breathe;

  @override
  State<ShuraMarkIntro> createState() => _ShuraMarkIntroState();
}

class _ShuraMarkIntroState extends State<ShuraMarkIntro> with TickerProviderStateMixin {
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  late final _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void initState() {
    super.initState();
    if (widget.breathe) {
      _open.addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) _breath.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _open.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return ShuraMark(size: widget.size, color: widget.color);
    return AnimatedBuilder(
      animation: Listenable.merge([_open, _breath]),
      builder: (context, _) {
        final t = const SpringCurve(damping: .62, response: .7).transform(_open.value);
        final b = Curves.easeInOut.transform(_breath.value);
        return Transform.scale(
          scale: .86 + .14 * Motion.glide.transform(_open.value) + .015 * b,
          child: ShuraMark(size: widget.size, spread: t * (1 - .04 * b), color: widget.color),
        );
      },
    );
  }
}
