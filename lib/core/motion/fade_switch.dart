import 'package:material_ui/material_ui.dart';

import 'springs.dart';

/// Cross-fade with a slight rise: used whenever content replaces content
/// (loading -> loaded, tab -> tab, filter -> filter).
class FadeSwitch extends StatelessWidget {
  const FadeSwitch({super.key, required this.child, this.duration = Motion.base, this.offset = 14});

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: duration * .6,
      switchInCurve: Motion.glide,
      switchOutCurve: Curves.easeOutCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: AnimatedBuilder(
          animation: a,
          child: child,
          builder: (_, c) => Transform.translate(offset: Offset(0, offset * (1 - a.value)), child: c),
        ),
      ),
      child: child,
    );
  }
}

/// A number that rolls up or down when it changes (likes, replies).
class RollingCount extends StatelessWidget {
  const RollingCount(this.value, {super.key, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.base,
      switchInCurve: Motion.land,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, a) {
        final up = (child.key as ValueKey<int>).value >= value;
        return ClipRect(
          child: SlideTransition(
            position: Tween(begin: Offset(0, up ? .7 : -.7), end: Offset.zero).animate(a),
            child: FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: Text('$value', key: ValueKey(value), style: style),
    );
  }
}
