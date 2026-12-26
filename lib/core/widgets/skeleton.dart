import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Slow, soft shimmer for loading placeholders.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});
  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final x = -1.5 + 3 * Curves.easeInOut.transform(_c.value);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (r) => LinearGradient(
            begin: Alignment(x - .6, -.2),
            end: Alignment(x + .6, .2),
            colors: [p.sunk, p.isDark ? p.line : p.surface, p.sunk],
          ).createShader(r),
          child: child,
        );
      },
    );
  }
}

class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height = 12, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: context.pal.sunk, borderRadius: BorderRadius.circular(radius)),
      );
}

/// A column of card-shaped placeholders.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5, this.tall = false});
  final int count;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Shimmer(
      child: Column(children: [
        for (var i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(22)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Bone(width: 40, height: 40, radius: tall ? 20 : 13),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Bone(width: 120.0 + (i % 3) * 30),
                  const SizedBox(height: 10),
                  const Bone(),
                  if (tall) ...[const SizedBox(height: 8), Bone(width: 180.0 - (i % 2) * 40)],
                ]),
              ),
            ]),
          ),
      ]),
    );
  }
}
