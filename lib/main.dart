import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/deep_links.dart';
import 'app/di.dart';
import 'app/shura_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  await sl<DeepLinks>().start();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
  ));
  runApp(const ShuraApp());
}
