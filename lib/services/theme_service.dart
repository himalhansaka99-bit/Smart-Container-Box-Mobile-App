import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const _key = 'is_dark_mode';
  static final notifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_key) ?? true;
    notifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = notifier.value == ThemeMode.dark;
    notifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
    await prefs.setBool(_key, !isDark);
  }

  static bool get isDark => notifier.value == ThemeMode.dark;
}
