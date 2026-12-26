import 'package:material_ui/material_ui.dart';

import '../../core/motion/fade_switch.dart';
import '../../core/motion/press.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/page_glyph.dart';

/// Thumb with a soft pop and a rolling count.
class LikeButton extends StatelessWidget {
  const LikeButton({super.key, required this.liked, required this.count, required this.onTap});
  final bool liked;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = liked ? p.brand : p.inkSoft;
    return Pressable(
      onTap: onTap,
      scale: .9,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.glide,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(color: liked ? p.brandWash : p.sunk, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(liked),
            tween: Tween(begin: liked ? .55 : 1, end: 1),
            duration: Motion.calm,
            curve: Motion.pop,
            builder: (_, s, child) => Transform.rotate(angle: liked ? (1 - s) * -.5 : 0, child: Transform.scale(scale: s, child: child)),
            child: ShuraIcon(liked ? 'thumb-up' : 'empty-like', size: 17, color: c),
          ),
          const SizedBox(width: 6),
          RollingCount(count, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: c, height: 1.2)),
        ]),
      ),
    );
  }
}
