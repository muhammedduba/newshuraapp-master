import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shura_app_v1/app/di.dart';
import 'package:shura_app_v1/core/storage/local_store.dart';
import 'package:shura_mock_server/shura_mock_server.dart';

const mockBase = 'http://mock.shura.test$basePath';

/// An http client that answers from the mock server in-process, so tests
/// see exactly what the app would get from the server over the network.
http.Client mockClient(shelf.Handler handler) => MockClient((req) async {
      final res = await handler(shelf.Request(req.method, req.url, headers: req.headers, body: req.bodyBytes));
      final bytes = await res.read().expand((c) => c).toList();
      return http.Response.bytes(bytes, res.statusCode, headers: res.headers, request: req);
    });

Future<void> bootApp({String lang = 'ar', Map<String, Object> prefs = const {}, String? theme}) async {
  SharedPreferences.setMockInitialValues({
    LocalStore.kServer: mockBase,
    LocalStore.kLanguage: lang,
    LocalStore.kTheme: ?theme,
    ...prefs,
  });
  await setupDependencies(
    store: await LocalStore.open(),
    client: mockClient(buildHandler(publicUrl: 'http://mock.shura.test')),
  );
}

bool _fontsLoaded = false;

/// Real fonts in screenshots (tests otherwise draw boxes).
Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  final cairo = FontLoader('Cairo');
  for (final w in ['Light', 'Regular', 'SemiBold', 'Bold', 'Black']) {
    cairo.addFont(rootBundle.load('assets/fonts/Cairo/Cairo-$w.ttf'));
  }
  await cairo.load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

/// iPhone 15-like screen with notch and home bar.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

/// Lets springs, rises and route transitions finish (several app widgets
/// breathe forever, so pumpAndSettle would never return).
Future<void> settle(WidgetTester tester, [int ms = 1600]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
