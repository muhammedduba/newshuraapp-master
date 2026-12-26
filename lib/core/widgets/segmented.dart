import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/springs.dart';
import '../theme/palette.dart';

/// Sliding pill control. The thumb glides between options with a spring.
class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.labels, required this.index, required this.onChanged, this.badges});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final List<int>? badges;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth / labels.length;
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final x = rtl ? c.maxWidth - w * (index + 1) : w * index;
      return Container(
        height: 40,
        decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(99)),
        padding: const EdgeInsets.all(3),
        child: Stack(children: [
          AnimatedPositioned(
            duration: Motion.calm,
            curve: Motion.land,
            left: x,
            width: w - 6,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(99),
                boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: p.isDark ? .4 : .08), blurRadius: 10, offset: const Offset(0, 2))],
              ),
            ),
          ),
          Row(children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (i == index) return;
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: Motion.base,
                      curve: Motion.glide,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: i == index ? FontWeight.w700 : FontWeight.w600,
                        color: i == index ? p.ink : p.inkSoft,
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis)),
                        if ((badges?[i] ?? 0) > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: p.rose, borderRadius: BorderRadius.circular(99)),
                            child: Text('${badges![i]}',
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3)),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ]),
      );
    });
  }
}
