import 'package:ecommerce_app/core/settings/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsCubit', () {
    test('defaults to light theme and English locale', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.locale, const Locale('en'));
      await cubit.close();
    });

    test('toggleTheme and toggleLocale persist across restarts', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);

      await cubit.toggleTheme();
      expect(cubit.state.isDark, isTrue);

      await cubit.toggleLocale();
      expect(cubit.state.isArabic, isTrue);
      await cubit.close();

      final restored = SettingsCubit(prefs);
      expect(restored.state.themeMode, ThemeMode.dark);
      expect(restored.state.locale, const Locale('ar'));
      await restored.close();
    });
  });
}
