import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';

import 'springs.dart';

/// Drill-down push: the iOS page slide with parallax and edge swipe back.
Future<T?> pushPage<T>(BuildContext context, Widget page, {String? name}) =>
    Navigator.of(context).push<T>(CupertinoPageRoute<T>(builder: (_) => page, settings: RouteSettings(name: name)));

/// A full-screen layer that rises and fades in, for focused tasks (compose,
/// pick a page to move to). Swipe-down style exit.
Future<T?> presentLayer<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: Motion.calm,
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, a, s, child) {
      final t = CurvedAnimation(parent: a, curve: Motion.glide, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: const Interval(0, .6, curve: Curves.easeOut)),
        child: SlideTransition(
          position: Tween(begin: const Offset(0, .08), end: Offset.zero).animate(t),
          child: child,
        ),
      );
    },
  ));
}

/// Bottom sheet with a calm spring and a soft scrim.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder, {bool scroll = true}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scroll,
    useSafeArea: true,
    sheetAnimationStyle: AnimationStyle(
      curve: Motion.glide,
      duration: Motion.calm,
      reverseCurve: Curves.easeInCubic,
      reverseDuration: const Duration(milliseconds: 300),
    ),
    builder: builder,
  );
}
