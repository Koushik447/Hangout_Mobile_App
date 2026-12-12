import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/prefs_storage.dart';

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});

class ThemeNotifier extends Notifier<ThemeMode> {
  static const _themeKey = 'app_theme_mode';

  @override
  ThemeMode build() {
    // Load the saved theme on startup. Default to system if not found.
    final prefs = ref.watch(sharedPrefsProvider);
    final savedTheme = prefs.getString(_themeKey);

    if (savedTheme == 'light') return ThemeMode.light;
    if (savedTheme == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  void toggleTheme() {
    final prefs = ref.read(sharedPrefsProvider);
    if (state == ThemeMode.light) {
      state = ThemeMode.dark;
      prefs.setString(_themeKey, 'dark');
    } else {
      state = ThemeMode.light;
      prefs.setString(_themeKey, 'light');
    }
  }
}