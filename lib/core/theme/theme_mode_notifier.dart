import 'package:flutter/material.dart';
import '../database/local_storage.dart';

class ThemeModeNotifier extends ChangeNotifier {
  final LocalStorage _localStorage;
  late ThemeMode _themeMode;

  ThemeModeNotifier(this._localStorage) {
    final modeStr = _localStorage.getThemeMode();
    _themeMode = _parseThemeMode(modeStr);
  }

  ThemeMode get themeMode => _themeMode;

  String get themeModeString => _localStorage.getThemeMode();

  Future<void> updateThemeMode(String modeStr) async {
    await _localStorage.setThemeMode(modeStr);
    _themeMode = _parseThemeMode(modeStr);
    notifyListeners();
  }

  ThemeMode _parseThemeMode(String modeStr) {
    switch (modeStr) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
