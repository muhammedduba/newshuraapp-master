import 'dart:io';

import 'package:shelf/shelf_io.dart' as io;
import 'package:shura_mock_server/shura_mock_server.dart';

/// dart run bin/server.dart [--port 8080] [--public http://192.168.1.20:8080]
Future<void> main(List<String> args) async {
  String? arg(String name) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final port = int.tryParse(arg('--port') ?? Platform.environment['PORT'] ?? '') ?? 8080;
  final public = arg('--public') ?? 'http://localhost:$port';
  final server = await io.serve(buildHandler(publicUrl: public), InternetAddress.anyIPv4, port);
  stdout
    ..writeln('Shura mock server on http://${server.address.address}:${server.port}')
    ..writeln('App server address: $public$basePath')
    ..writeln('Demo login: $demoEmail / $demoPassword');
}
