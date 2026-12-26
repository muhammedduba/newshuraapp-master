import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'springs.dart';

/// Content rises from slightly below, sharpening into place.
class RiseIn extends StatefulWidget {
  const RiseIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.distance = 22,
    this.duration = const Duration(milliseconds: 680),
    this.from = 0.96,
  });

  /// Helper for staggered lists.
  RiseIn.index(int i,
      {super.key,
      required this.child,
      int stepMs = 55,
      int maxSteps = 10,
      this.distance = 22,
      this.duration = const Duration(milliseconds: 680),
      this.from = .96})
      : delay = Duration(milliseconds: stepMs * (i.clamp(0, maxSteps)));

  final Widget child;
  final Duration delay;
  final double distance;
  final Duration duration;
  final double from;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Motion.glide.transform(_c.value);
        final s = Motion.land.transform(_c.value);
        return Opacity(
          opacity: Curves.easeOut.transform(_c.value.clamp(0, 1)),
          child: Transform.translate(
            offset: Offset(0, widget.distance * (1 - t)),
            child: Transform.scale(scale: widget.from + (1 - widget.from) * s, child: child),
          ),
        );
      },
    );
  }
}
