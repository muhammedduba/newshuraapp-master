import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Downloads a file into the app's documents folder and opens it with the
/// phone's own viewer (the old app did the same). Falls back to the browser.
Future<bool> downloadAndOpen(String url, String? name, {void Function(double)? onProgress}) async {
  try {
    final req = await http.Client().send(http.Request('GET', Uri.parse(url)));
    final total = req.contentLength ?? 0;
    final bytes = <int>[];
    await for (final chunk in req.stream) {
      bytes.addAll(chunk);
      if (total > 0) onProgress?.call(bytes.length / total);
    }
    final dir = await getApplicationDocumentsDirectory();
    final safe = (name == null || name.isEmpty ? Uri.parse(url).pathSegments.last : name).replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final file = File('${dir.path}/$safe');
    await file.writeAsBytes(bytes);
    final r = await OpenFilex.open(file.path);
    return r.type == ResultType.done;
  } catch (_) {
    return launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
