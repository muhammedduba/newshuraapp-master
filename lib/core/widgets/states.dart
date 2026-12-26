import 'package:material_ui/material_ui.dart';

import '../motion/press.dart';
import '../motion/rise_in.dart';
import '../theme/palette.dart';
import 'shura_mark.dart';

/// Calm empty state: the folded mark and one line.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.action, this.onAction});
  final String title;
  final String? message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return RiseIn(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 92,
            height: 92,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.brandWash, shape: BoxShape.circle),
            child: ShuraMark(size: 40, spread: .35, color: p.brand.withValues(alpha: .8)),
          ),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: context.type.titleMedium),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, textAlign: TextAlign.center, style: context.type.bodySmall),
          ],
          if (action != null && onAction != null) ...[
            const SizedBox(height: 18),
            SoftButton(label: action!, onTap: onAction!),
          ],
        ]),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(color: p.brandWash, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 18, color: p.brandDeep), const SizedBox(width: 6)],
          Text(label, style: context.type.labelLarge!.copyWith(color: p.isDark ? p.brand : p.brandDeep)),
        ]),
      ),
    );
  }
}

/// Primary action: filled, springy, and it morphs into a spinner while busy.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.busy = false, this.icon});
  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final enabled = onTap != null && !busy;
    return Pressable(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: const Cubic(.16, 1, .3, 1),
        height: 54,
        decoration: BoxDecoration(
          color: enabled || busy ? p.brand : p.brand.withValues(alpha: .45),
          borderRadius: BorderRadius.circular(18),
          boxShadow: enabled
              ? [BoxShadow(color: p.brand.withValues(alpha: .28), blurRadius: 20, offset: const Offset(0, 8))]
              : null,
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: busy
              ? const SizedBox(
                  key: ValueKey('busy'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                )
              : Row(key: const ValueKey('idle'), mainAxisSize: MainAxisSize.min, children: [
                  Text(label,
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
                  if (icon != null) ...[const SizedBox(width: 8), Icon(icon, color: Colors.white, size: 20)],
                ]),
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.retryLabel, required this.onRetry});
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return RiseIn(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: p.roseWash, shape: BoxShape.circle),
            child: Icon(Icons.cloud_off_rounded, color: p.rose, size: 34),
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: context.type.titleSmall),
          const SizedBox(height: 16),
          SoftButton(label: retryLabel, icon: Icons.refresh_rounded, onTap: onRetry),
        ]),
      ),
    );
  }
}
