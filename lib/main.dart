import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:shura_app_v1/core/utilities/init_uni_link.dart';
import 'package:shura_app_v1/feature/presentation/bloc/languages/languages_bloc.dart';
import 'feature/data/datasources/local_source/objext_box_db.dart';
import 'feature/presentation/bloc/authentication/auth/authentication_bloc.dart';
import 'feature/presentation/bloc/font_size/font_size_bloc.dart';
import 'feature/presentation/shura_app.dart';
import 'injection_container.dart' as di;
import 'package:flutter_phoenix/flutter_phoenix.dart';

import 'injection_container.dart';


class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

late ObjectBoxDB objectBox;
late final logger;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  final outLinkUri = await initUniLinks();
  // await setDefaultSettingForApp();
  //await FlutterDownloader.initialize(debug: false);
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = new MyHttpOverrides();
  objectBox = await ObjectBoxDB.create();
  logger = Logger(
      printer: PrettyPrinter(
          colors: true,
          methodCount: 0,
          errorMethodCount: 0,
          printEmojis: true,
          lineLength: 0));
  
  runApp(
    Phoenix(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => sl<AuthenticationBloc>()..add(AppStarted()),
          ),
          BlocProvider(
            create: (context) => sl<LanguagesBloc>(),
          ),
          BlocProvider(
            create: (context) => sl<FontSizeBloc>(),
          ),
        ],
        child: ShuraApp(
          linkUri: outLinkUri,
        ),
      ),
    ),
  );
}
