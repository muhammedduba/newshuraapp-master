import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';

import '../../core/l10n/strings.dart';
import '../../core/motion/press.dart';
import '../../core/motion/springs.dart';
import '../../core/theme/palette.dart';
import '../../core/utils/file_kind.dart';
import '../../core/utils/html_text.dart';
import '../../core/widgets/html_view.dart';
import '../../core/widgets/page_glyph.dart';
import '../../core/widgets/toast.dart';
import 'open_file.dart';

/// The body of a discussion or a reply: text, a picture, or a file.
class PostContent extends StatelessWidget {
  const PostContent({super.key, required this.type, this.content, this.url, this.fileName, this.size, this.maxLines, this.heroTag});

  final String? type;
  final String? content;
  final String? url;
  final String? fileName;
  final String? size;
  final int? maxLines;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final kind = type ?? 'text';
    if (kind == 'text') return MentionText(htmlToText(content), maxLines: maxLines);
    if (kind == 'img' && url != null) return _Picture(url: url!, heroTag: heroTag ?? url!);
    return FileChip(name: fileName ?? content ?? '', size: size, url: url, type: _ext(fileName ?? url ?? ''));
  }

  static String _ext(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).split('?').first;
  }
}

/// Text with @mentions picked out in the brand colour.
class MentionText extends StatelessWidget {
  const MentionText(this.text, {super.key, this.maxLines, this.style});
  final String text;
  final int? maxLines;
  final TextStyle? style;

  static final _mention = RegExp(r'@[\p{L}\p{N}_.]+', unicode: true);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final base = style ?? context.type.bodyMedium!;
    final spans = <TextSpan>[];
    var i = 0;
    for (final m in _mention.allMatches(text)) {
      if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
      spans.add(TextSpan(text: '\u2068${m.group(0)}\u2069', style: TextStyle(color: p.isDark ? p.brand : p.brandDeep, fontWeight: FontWeight.w700)));
      i = m.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(
      TextSpan(children: spans),
      style: base,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textDirection: directionOf(text),
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture({required this.url, required this.heroTag});
  final String url;
  final Object heroTag;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      scale: .985,
      onTap: () => Navigator.of(context).push(PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: Motion.calm,
        reverseTransitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (_, _, _) => ImageViewer(url: url, heroTag: heroTag),
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      )),
      child: Hero(
        tag: heroTag,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 300),
              placeholder: (_, _) => ColoredBox(color: p.sunk),
              errorWidget: (_, _, _) => ColoredBox(
                color: p.sunk,
                child: Center(child: Icon(Icons.image_not_supported_outlined, color: p.inkFaint)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ImageViewer extends StatelessWidget {
  const ImageViewer({super.key, required this.url, required this.heroTag});
  final String url;
  final Object heroTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PhotoView(
          imageProvider: CachedNetworkImageProvider(url),
          heroAttributes: PhotoViewHeroAttributes(tag: heroTag),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 3,
          backgroundDecoration: const BoxDecoration(color: Colors.black),
        ),
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 8,
          end: 12,
          child: Pressable(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }
}

/// An attached file: tap downloads it and opens it with the phone's viewer.
class FileChip extends StatefulWidget {
  const FileChip({super.key, required this.name, this.size, this.url, this.type});
  final String name;
  final String? size;
  final String? url;
  final String? type;

  @override
  State<FileChip> createState() => _FileChipState();
}

class _FileChipState extends State<FileChip> {
  double? _progress;

  Future<void> _open() async {
    final url = widget.url;
    if (url == null || _progress != null) return;
    setState(() => _progress = 0);
    final ok = await downloadAndOpen(url, widget.name, onProgress: (v) => mounted ? setState(() => _progress = v) : null);
    if (!mounted) return;
    setState(() => _progress = null);
    if (!ok) Toast.show(context, context.t('could_not_open_file'), tone: ToastTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final kind = FileKind.of(widget.type);
    return Pressable(
      onTap: widget.url == null ? null : _open,
      scale: .98,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          PageGlyph(kind: kind, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.titleSmall),
              Text(
                [context.t(kind.labelKey), if (widget.size != null && widget.size!.isNotEmpty) widget.size!].join(' · '),
                style: context.type.bodySmall,
              ),
            ]),
          ),
          SizedBox(
            width: 32,
            height: 32,
            child: _progress == null
                ? ShuraIcon('download', size: 20, color: p.inkSoft)
                : CircularProgressIndicator(value: _progress == 0 ? null : _progress, strokeWidth: 2.4),
          ),
        ]),
      ),
    );
  }
}
