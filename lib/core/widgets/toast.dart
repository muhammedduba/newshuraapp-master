import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../motion/springs.dart';
import '../theme/palette.dart';

enum ToastTone { info, success, error }

/// A small pill that drops in from the top and floats away.
abstract final class Toast {
  static OverlayEntry? _entry;
  static Timer? _timer;
  static final _key = GlobalKey<_ToastViewState>();

  static void show(BuildContext context, String message, {ToastTone tone = ToastTone.info}) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _timer?.cancel();
    _entry?.remove();
    _entry = OverlayEntry(builder: (_) => _ToastView(key: _key, message: message, tone: tone));
    overlay.insert(_entry!);
    _timer = Timer(const Duration(milliseconds: 2400), () async {
      await _key.currentState?.leave();
      _entry?.remove();
      _entry = null;
    });
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({super.key, required this.message, required this.tone});
  final String message;
  final ToastTone tone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.calm, reverseDuration: const Duration(milliseconds: 320))..forward();

  Future<void> leave() async {
    if (mounted) await _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final (icon, color) = switch (widget.tone) {
      ToastTone.success => (Icons.check_circle_rounded, p.brand),
      ToastTone.error => (Icons.error_rounded, p.rose),
      ToastTone.info => (Icons.auto_awesome_rounded, p.gold),
    };
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 10,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = _c.status == AnimationStatus.reverse ? Curves.easeIn.transform(_c.value) : Motion.land.transform(_c.value);
            return Opacity(
              opacity: _c.value.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(0, -28 * (1 - t)),
                child: Transform.scale(scale: .92 + .08 * t, child: child),
              ),
            );
          },
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                  color: p.isDark ? p.sunk : p.ink,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3, color: p.isDark ? p.ink : p.canvas)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
