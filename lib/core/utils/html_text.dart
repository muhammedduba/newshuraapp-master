import 'package:html/parser.dart' as html;

/// Plain text from a small HTML snippet (event texts, previews).
String htmlToText(String? source) {
  if (source == null || source.isEmpty) return '';
  final doc = html.parse(source);
  return (doc.body?.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
}
