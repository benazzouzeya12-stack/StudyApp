import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode mode = ThemeMode.system;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString('theme_mode');
    mode = v == 'dark'
        ? ThemeMode.dark
        : v == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(
        'theme_mode',
        m == ThemeMode.dark
            ? 'dark'
            : m == ThemeMode.light
                ? 'light'
                : 'system');
  }
}
