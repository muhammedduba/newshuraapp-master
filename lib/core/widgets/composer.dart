import 'package:material_ui/material_ui.dart';

import '../motion/press.dart';
import '../motion/springs.dart';
import '../theme/palette.dart';
import 'page_glyph.dart';

/// Writing bar pinned to the bottom: attach, text, send. The send button
/// grows in only when there is something to send.
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.hint,
    required this.onSend,
    this.onAttach,
    this.enabled = true,
    this.lockedLabel,
    this.busy = false,
  });

  final String hint;
  final Future<bool> Function(String text) onSend;
  final VoidCallback? onAttach;
  final bool enabled;
  final String? lockedLabel;
  final bool busy;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final v = _text.text.trim();
    if (v.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await widget.onSend(v);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final canSend = _text.text.trim().isNotEmpty;
    final bottom = MediaQuery.paddingOf(context).bottom;
    if (!widget.enabled) {
      return Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottom),
        decoration: BoxDecoration(color: p.surface, border: Border(top: BorderSide(color: p.line, width: .6))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ShuraIcon('lock', size: 18, color: p.inkSoft),
          const SizedBox(width: 8),
          Text(widget.lockedLabel ?? '', style: context.type.labelMedium),
        ]),
      );
    }
    return Container(
      padding: EdgeInsets.fromLTRB(10, 8, 10, 8 + bottom),
      decoration: BoxDecoration(color: p.surface, border: Border(top: BorderSide(color: p.line, width: .6))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (widget.onAttach != null)
          Pressable(
            onTap: widget.onAttach,
            scale: .88,
            child: SizedBox(width: 42, height: 46, child: Center(child: ShuraIcon('attachment', size: 22, color: p.inkSoft))),
          ),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(23)),
            child: TextField(
              controller: _text,
              focusNode: _focus,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
              style: context.type.bodyMedium,
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.land,
          child: canSend || _sending
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Pressable(
                    onTap: _send,
                    scale: .86,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: p.brand, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: _sending || widget.busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                          : Transform.flip(
                              flipX: Directionality.of(context) == TextDirection.rtl,
                              child: const ShuraIcon('send', size: 20, color: Colors.white),
                            ),
                    ),
                  ),
                )
              : const SizedBox(height: 46),
        ),
      ]),
    );
  }
}
