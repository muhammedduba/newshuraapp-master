import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/storage/local_store.dart';

enum TextSize {
  small(.92, '1.1'),
  medium(1.0, '1.2'),
  large(1.14, '1.4');

  const TextSize(this.scale, this.stored);
  final double scale;

  /// The value the old app stored, kept so existing settings carry over.
  final String stored;
}

class SettingsState extends Equatable {
  const SettingsState({this.locale, this.textSize = TextSize.medium, this.themeMode = ThemeMode.system});
  final Locale? locale;
  final TextSize textSize;
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [locale, textSize, themeMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._store) : super(_read(_store));
  final LocalStore _store;

  static SettingsState _read(LocalStore s) {
    final lang = s.read(LocalStore.kLanguage);
    final size = TextSize.values.firstWhere((v) => v.stored == s.read(LocalStore.kFontSize), orElse: () => TextSize.medium);
    final theme = ThemeMode.values.firstWhere((v) => v.name == s.read(LocalStore.kTheme), orElse: () => ThemeMode.system);
    return SettingsState(locale: lang == null ? null : Locale(lang), textSize: size, themeMode: theme);
  }

  Future<void> setLocale(Locale locale) async {
    await _store.write(LocalStore.kLanguage, locale.languageCode);
    emit(SettingsState(locale: locale, textSize: state.textSize, themeMode: state.themeMode));
  }

  Future<void> setTextSize(TextSize size) async {
    await _store.write(LocalStore.kFontSize, size.stored);
    emit(SettingsState(locale: state.locale, textSize: size, themeMode: state.themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _store.write(LocalStore.kTheme, mode.name);
    emit(SettingsState(locale: state.locale, textSize: state.textSize, themeMode: mode));
  }
}
