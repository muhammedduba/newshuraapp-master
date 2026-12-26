import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/motion/springs.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/palette.dart';
import '../core/widgets/shura_mark.dart';
import '../features/login/login_page.dart';
import '../features/shell/shell_page.dart';
import 'di.dart';
import 'session_cubit.dart';
import 'settings_cubit.dart';

class ShuraApp extends StatelessWidget {
  const ShuraApp({super.key, this.showSplash = true});

  /// Tests skip the opening animation.
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SessionCubit(sl(), sl())..restore()),
        BlocProvider(create: (_) => SettingsCubit(sl())),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) => MaterialApp(
          title: 'Shura',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Palette.light),
          darkTheme: AppTheme.build(Palette.dark),
          themeMode: settings.themeMode,
          themeAnimationDuration: Motion.calm,
          themeAnimationCurve: Motion.drift,
          locale: settings.locale,
          supportedLocales: Strings.supported,
          localizationsDelegates: [Strings.delegate, ...GlobalMaterialLocalizations.delegates],
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(settings.textSize.scale * mq.textScaler.scale(1).clamp(.85, 1.3))),
              child: child!,
            );
          },
          home: _Gate(showSplash: showSplash),
        ),
      ),
    );
  }
}

class _Gate extends StatefulWidget {
  const _Gate({required this.showSplash});
  final bool showSplash;

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  late bool _splash = widget.showSplash;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    if (_splash) _t = Timer(const Duration(milliseconds: 1250), () => mounted ? setState(() => _splash = false) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      buildWhen: (a, b) => a.status != b.status || a.generation != b.generation,
      builder: (context, s) {
        final Widget page;
        if (_splash || s.status == SessionStatus.unknown) {
          page = const _Splash(key: ValueKey('splash'));
        } else if (s.status == SessionStatus.signedOut) {
          page = LoginPage(key: ValueKey('login${s.generation}'));
        } else {
          page = ShellPage(key: ValueKey('shell${s.generation}'));
        }
        return AnimatedSwitcher(
          duration: Motion.slow,
          switchInCurve: Motion.glide,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: Tween(begin: .985, end: 1.0).animate(a), child: child),
          ),
          child: page,
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.canvas,
      body: Center(child: ShuraMarkIntro(size: 84, color: p.brand)),
    );
  }
}
