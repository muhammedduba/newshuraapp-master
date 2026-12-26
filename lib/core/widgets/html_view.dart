import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as parser;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/palette.dart';

/// Renders page HTML natively (headings, paragraphs, lists, quotes, tables,
/// images, links) so pages read like the rest of the app and scroll with it.
/// Each block picks its own reading direction from its first letters.
class HtmlView extends StatelessWidget {
  const HtmlView(this.source, {super.key});
  final String source;

  @override
  Widget build(BuildContext context) {
    final body = parser.parse(source).body;
    if (body == null) return const SizedBox.shrink();
    final r = _Renderer(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: r.blocks(body.nodes));
  }
}

final _rtlChars = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFD\uFE70-\uFEFC]');
final _ltrChars = RegExp(r'[A-Za-z\u00C0-\u024F\u3040-\u30FF\u4E00-\u9FFF]');

TextDirection? directionOf(String text) {
  for (final ch in text.characters) {
    if (_rtlChars.hasMatch(ch)) return TextDirection.rtl;
    if (_ltrChars.hasMatch(ch)) return TextDirection.ltr;
  }
  return null;
}

class _Renderer {
  _Renderer(this.context) : p = context.pal, t = context.type;
  final BuildContext context;
  final Palette p;
  final TextTheme t;

  static const _blockTags = {
    'p',
    'div',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ul',
    'ol',
    'li',
    'blockquote',
    'table',
    'hr',
    'pre',
    'img',
    'section',
    'article',
    'figure',
  };

  List<Widget> blocks(List<dom.Node> nodes, {int depth = 0}) {
    final out = <Widget>[];
    final inline = <dom.Node>[];
    void flush() {
      if (inline.isEmpty) return;
      final span = TextSpan(children: [for (final n in inline) ..._spans(n, t.bodyLarge!)]);
      if (span.toPlainText().trim().isNotEmpty) out.add(_para(span, t.bodyLarge!));
      inline.clear();
    }

    for (final n in nodes) {
      if (n is dom.Element && _blockTags.contains(n.localName)) {
        flush();
        final w = _block(n, depth);
        if (w != null) out.add(w);
      } else {
        inline.add(n);
      }
    }
    flush();
    return out;
  }

  Widget _para(InlineSpan span, TextStyle style, {EdgeInsets pad = const EdgeInsets.only(bottom: 14)}) {
    final dir = directionOf(span.toPlainText());
    return Padding(
      padding: pad,
      child: Text.rich(span, style: style, textDirection: dir, textAlign: TextAlign.start),
    );
  }

  Widget? _block(dom.Element e, int depth) {
    switch (e.localName) {
      case 'h1':
      case 'h2':
        return _para(TextSpan(children: _children(e, t.headlineSmall!)), t.headlineSmall!, pad: const EdgeInsets.only(top: 10, bottom: 12));
      case 'h3':
      case 'h4':
      case 'h5':
      case 'h6':
        return _para(TextSpan(children: _children(e, t.titleLarge!)), t.titleLarge!, pad: const EdgeInsets.only(top: 6, bottom: 10));
      case 'p':
      case 'section':
      case 'article':
      case 'figure':
      case 'div':
        final kids = blocks(e.nodes, depth: depth);
        if (kids.isEmpty) return null;
        return kids.length == 1 ? kids.first : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids);
      case 'ul':
      case 'ol':
        final ordered = e.localName == 'ol';
        final items = e.children.where((c) => c.localName == 'li').toList();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (var i = 0; i < items.length; i++) _listItem(items[i], ordered ? '${i + 1}.' : '•', depth)],
          ),
        );
      case 'li':
        return _listItem(e, '•', depth);
      case 'blockquote':
        final text = e.text;
        final dir = directionOf(text) ?? Directionality.of(context);
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 12, 10),
          decoration: BoxDecoration(
            color: p.brandWash.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(14),
            border: BorderDirectional(start: BorderSide(color: p.brand, width: 3)),
          ),
          child: Directionality(
            textDirection: dir,
            child: DefaultTextStyle.merge(
              style: t.bodyLarge!.copyWith(fontStyle: FontStyle.italic, color: p.inkSoft),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: blocks(e.nodes, depth: depth),
              ),
            ),
          ),
        );
      case 'hr':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Divider(color: p.line, height: 1),
        );
      case 'pre':
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.sunk, borderRadius: BorderRadius.circular(14)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              e.text,
              style: TextStyle(fontFamily: 'monospace', fontSize: 13, color: p.ink, height: 1.5),
            ),
          ),
        );
      case 'img':
        return _image(e.attributes['src']);
      case 'table':
        return _table(e);
    }
    return null;
  }

  Widget _listItem(dom.Element li, String marker, int depth) {
    final nested = li.children.where((c) => c.localName == 'ul' || c.localName == 'ol').toList();
    final inlineNodes = li.nodes.where((n) => !(n is dom.Element && (n.localName == 'ul' || n.localName == 'ol'))).toList();
    final span = TextSpan(children: [for (final n in inlineNodes) ..._spans(n, t.bodyLarge!)]);
    final dir = directionOf(span.toPlainText()) ?? Directionality.of(context);
    return Directionality(
      textDirection: dir,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 4.0 + depth * 18, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    marker,
                    style: t.bodyLarge!.copyWith(color: p.brand, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(child: Text.rich(span, style: t.bodyLarge)),
              ],
            ),
            for (final n in nested) _block(n, depth + 1)!,
          ],
        ),
      ),
    );
  }

  Widget _image(String? src) {
    if (src == null || !src.startsWith('http')) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CachedNetworkImage(
          imageUrl: src,
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(height: 180, color: p.sunk),
          errorWidget: (_, _, _) => Container(
            height: 120,
            color: p.sunk,
            alignment: Alignment.center,
            child: Icon(Icons.image_not_supported_outlined, color: p.inkFaint),
          ),
        ),
      ),
    );
  }

  Widget _table(dom.Element table) {
    final rows = table.querySelectorAll('tr');
    if (rows.isEmpty) return const SizedBox.shrink();
    final cols = rows.map((r) => r.children.length).fold<int>(0, (a, b) => a > b ? a : b);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: cols <= 3 ? BoxConstraints.tightFor(width: box.maxWidth) : BoxConstraints(minWidth: box.maxWidth),
            child: Table(
              defaultColumnWidth: cols <= 3 ? const FlexColumnWidth() : const IntrinsicColumnWidth(flex: 1),
              border: TableBorder(
                horizontalInside: BorderSide(color: p.line, width: .7),
                verticalInside: BorderSide(color: p.line, width: .7),
              ),
              children: [
                for (var i = 0; i < rows.length; i++)
                  TableRow(
                    decoration: BoxDecoration(color: i == 0 ? p.sunk : p.surface),
                    children: [
                      for (var c = 0; c < cols; c++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          child: c < rows[i].children.length
                              ? Text.rich(
                                  TextSpan(children: _children(rows[i].children[c], t.bodyMedium!)),
                                  style: (rows[i].children[c].localName == 'th' || i == 0) ? t.titleSmall : t.bodyMedium,
                                  textDirection: directionOf(rows[i].children[c].text),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _children(dom.Element e, TextStyle base) => [for (final n in e.nodes) ..._spans(n, base)];

  List<InlineSpan> _spans(dom.Node n, TextStyle base) {
    if (n is dom.Text) {
      final text = n.text.replaceAll(RegExp(r'\s+'), ' ');
      return [TextSpan(text: text)];
    }
    if (n is! dom.Element) return const [];
    switch (n.localName) {
      case 'br':
        return const [TextSpan(text: '\n')];
      case 'b':
      case 'strong':
        return [
          TextSpan(
            style: const TextStyle(fontWeight: FontWeight.w700),
            children: _children(n, base),
          ),
        ];
      case 'i':
      case 'em':
        return [
          TextSpan(
            style: const TextStyle(fontStyle: FontStyle.italic),
            children: _children(n, base),
          ),
        ];
      case 'u':
        return [
          TextSpan(
            style: const TextStyle(decoration: TextDecoration.underline),
            children: _children(n, base),
          ),
        ];
      case 's':
      case 'strike':
      case 'del':
        return [
          TextSpan(
            style: const TextStyle(decoration: TextDecoration.lineThrough),
            children: _children(n, base),
          ),
        ];
      case 'code':
        return [
          TextSpan(
            text: n.text,
            style: TextStyle(fontFamily: 'monospace', fontSize: (base.fontSize ?? 15) * .9, backgroundColor: p.sunk),
          ),
        ];
      case 'mark':
        return [
          TextSpan(
            style: TextStyle(backgroundColor: p.goldWash),
            children: _children(n, base),
          ),
        ];
      case 'a':
        final href = n.attributes['href'];
        return [
          TextSpan(
            style: TextStyle(color: p.sky, decoration: TextDecoration.underline, decorationColor: p.sky.withValues(alpha: .4)),
            recognizer: href == null
                ? null
                : (TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(href), mode: LaunchMode.externalApplication)),
            children: _children(n, base),
          ),
        ];
      case 'img':
        return [WidgetSpan(child: _image(n.attributes['src']))];
      default:
        return _children(n, base);
    }
  }
}
