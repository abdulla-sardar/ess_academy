import 'package:flutter/material.dart';
import '../../services/storage_service.dart';

/// متحكم المظهر - يغيّر بين فاتح/داكن/نظام ويحفظ الاختيار
class ThemeController {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

  void load() {
    final saved = StorageService.getString('theme_mode');
    switch (saved) {
      case 'light':
        themeMode.value = ThemeMode.light;
        break;
      case 'dark':
        themeMode.value = ThemeMode.dark;
        break;
      default:
        themeMode.value = ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    themeMode.value = mode;
    String val = 'system';
    if (mode == ThemeMode.light) val = 'light';
    if (mode == ThemeMode.dark) val = 'dark';
    await StorageService.setString('theme_mode', val);
  }
}
