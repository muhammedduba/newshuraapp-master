import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';

abstract final class Radii {
  static const card = 22.0;
  static const tile = 16.0;
  static const chip = 999.0;
}

abstract final class AppTheme {
  static const font = 'Cairo';

  static ThemeData build(Palette p) {
    final scheme = ColorScheme(
      brightness: p.isDark ? Brightness.dark : Brightness.light,
      primary: p.brand,
      onPrimary: Colors.white,
      secondary: p.gold,
      onSecondary: Colors.white,
      error: p.rose,
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainerHighest: p.sunk,
      outline: p.line,
    );
    TextStyle s(double size, FontWeight w, Color c, {double h = 1.45, double ls = 0}) =>
        TextStyle(fontFamily: font, fontSize: size, fontWeight: w, color: c, height: h, letterSpacing: ls);

    final text = TextTheme(
      displaySmall: s(32, FontWeight.w700, p.ink, h: 1.2, ls: -.4),
      headlineSmall: s(24, FontWeight.w700, p.ink, h: 1.25, ls: -.2),
      titleLarge: s(19, FontWeight.w700, p.ink, h: 1.3),
      titleMedium: s(16, FontWeight.w600, p.ink, h: 1.35),
      titleSmall: s(14, FontWeight.w600, p.ink, h: 1.35),
      bodyLarge: s(16, FontWeight.w400, p.ink, h: 1.6),
      bodyMedium: s(14.5, FontWeight.w400, p.ink, h: 1.55),
      bodySmall: s(12.5, FontWeight.w400, p.inkSoft, h: 1.45),
      labelLarge: s(15, FontWeight.w600, p.ink, h: 1.2),
      labelMedium: s(13, FontWeight.w600, p.inkSoft, h: 1.2),
      labelSmall: s(11.5, FontWeight.w600, p.inkFaint, h: 1.2, ls: .2),
    );

    const ios = CupertinoPageTransitionsBuilder();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.canvas,
      canvasColor: p.canvas,
      fontFamily: font,
      textTheme: text,
      extensions: [p],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      dividerColor: p.line,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ios,
        TargetPlatform.iOS: ios,
        TargetPlatform.linux: ios,
        TargetPlatform.macOS: ios,
        TargetPlatform.windows: ios,
        TargetPlatform.fuchsia: ios,
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: p.ink,
        systemOverlayStyle: p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.brand,
        selectionColor: p.brand.withValues(alpha: .25),
        selectionHandleColor: p.brand,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.sunk,
        hintStyle: text.bodyMedium!.copyWith(color: p.inkFaint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.tile),
          borderSide: BorderSide(color: p.brand.withValues(alpha: .55), width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.tile),
          borderSide: BorderSide(color: p.rose.withValues(alpha: .7), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.tile),
          borderSide: BorderSide(color: p.rose, width: 1.4),
        ),
        errorStyle: text.bodySmall!.copyWith(color: p.rose),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.brand),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: p.shadow.withValues(alpha: p.isDark ? .55 : .28),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
    );
  }
}
