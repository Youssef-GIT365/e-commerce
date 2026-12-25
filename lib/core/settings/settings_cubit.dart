import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;

  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.locale = const Locale('en'),
  });

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isArabic => locale.languageCode == 'ar';

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale.languageCode];
}

class SettingsCubit extends Cubit<SettingsState> {
  static const String _themeKey = 'velora_theme_mode';
  static const String _localeKey = 'velora_locale';

  final SharedPreferences _prefs;

  SettingsCubit(this._prefs)
      : super(
          SettingsState(
            themeMode: _prefs.getString(_themeKey) == 'dark'
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: Locale(_prefs.getString(_localeKey) ?? 'en'),
          ),
        );

  Future<void> toggleTheme() async {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    await _prefs.setString(_themeKey, next == ThemeMode.dark ? 'dark' : 'light');
    emit(state.copyWith(themeMode: next));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode == ThemeMode.dark ? 'dark' : 'light');
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'ar' ? 'ar' : 'en';
    await _prefs.setString(_localeKey, code);
    emit(state.copyWith(locale: Locale(code)));
  }

  Future<void> toggleLocale() async {
    await setLocale(Locale(state.isArabic ? 'en' : 'ar'));
  }
}
