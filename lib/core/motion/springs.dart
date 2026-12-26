import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// A [Curve] that follows a damped spring, normalised so it ends exactly at 1.
class SpringCurve extends Curve {
  const SpringCurve({this.damping = .82, this.response = .55});

  /// 1 = critically damped (no overshoot). Lower values overshoot a little.
  final double damping;

  /// Seconds the spring takes to settle, like iOS `response`.
  final double response;

  @override
  double transformInternal(double t) {
    final stiffness = math.pow(2 * math.pi / response, 2).toDouble();
    final dampingCoeff = 4 * math.pi * damping / response;
    final sim = SpringSimulation(
      SpringDescription(mass: 1, stiffness: stiffness, damping: dampingCoeff),
      0,
      1,
      0,
    );
    return sim.x(t * response * 1.25);
  }
}

/// The app's motion vocabulary. Everything moves with long, quiet tails.
abstract final class Motion {
  /// Fast start, long silky tail (iOS-like ease out).
  static const glide = Cubic(.16, 1, .3, 1);

  /// Soft symmetric ease for cross-fades.
  static const drift = Cubic(.45, 0, .2, 1);

  /// Gentle spring with a hint of overshoot, for things that land.
  static const land = SpringCurve(damping: .78, response: .5);

  /// Calm spring, no visible overshoot.
  static const settle = SpringCurve(damping: .94, response: .55);

  /// A little bounce, for likes and bookmarks.
  static const pop = SpringCurve(damping: .5, response: .4);

  static const quick = Duration(milliseconds: 220);
  static const base = Duration(milliseconds: 420);
  static const calm = Duration(milliseconds: 560);
  static const slow = Duration(milliseconds: 760);

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
