import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// App texts from assets/langs/<code>.json (English is the fallback).
class Strings {
  Strings(this.locale, this._map, this._fallback);

  final Locale locale;
  final Map<String, String> _map;
  final Map<String, String> _fallback;

  static const supported = [Locale('en'), Locale('ar'), Locale('ja')];
  static const names = {'en': 'English', 'ar': 'العربية', 'ja': '日本語'};

  static final Map<String, Map<String, String>> _loaded = {};

  static Future<Map<String, String>> _load(String code) async {
    final hit = _loaded[code];
    if (hit != null) return hit;
    try {
      final raw = await rootBundle.loadString('assets/langs/$code.json');
      final m = (jsonDecode(raw) as Map).map((k, v) => MapEntry(k.toString(), v.toString()));
      return _loaded[code] = m;
    } catch (_) {
      return _loaded[code] = {};
    }
  }

  String t(String key) => _map[key] ?? _fallback[key] ?? key;

  /// Replaces {name} placeholders.
  String f(String key, Map<String, Object?> args) {
    var s = t(key);
    args.forEach((k, v) => s = s.replaceAll('{$k}', '${v ?? ''}'));
    return s;
  }

  static Strings of(BuildContext context) => Localizations.of<Strings>(context, Strings)!;

  static const delegate = _StringsDelegate();
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  bool isSupported(Locale locale) => Strings.supported.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<Strings> load(Locale locale) async {
    final en = await Strings._load('en');
    final m = locale.languageCode == 'en' ? en : await Strings._load(locale.languageCode);
    return Strings(locale, m, en);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<Strings> old) => false;
}

extension StringsX on BuildContext {
  String t(String key) => Strings.of(this).t(key);
  String tf(String key, Map<String, Object?> args) => Strings.of(this).f(key, args);
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
