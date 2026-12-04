import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _prefsKey = 'theme_mode';

  final Rx<ThemeMode> mode = ThemeMode.system.obs;
  SharedPreferences? _prefs;

  static ThemeController ensure() {
    if (Get.isRegistered<ThemeController>()) return Get.find<ThemeController>();
    return Get.put(ThemeController(), permanent: true);
  }

  static Future<ThemeController> init() async {
    final c = ensure();
    await c._load();
    return c;
  }

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final saved = _prefs!.getString(_prefsKey);
    final loaded = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
    if (loaded != mode.value) {
      mode.value = loaded;
      Get.changeThemeMode(loaded);
    }
  }

  Future<void> setMode(ThemeMode newMode) async {
    if (mode.value == newMode) return;
    mode.value = newMode;
    Get.changeThemeMode(newMode);
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_prefsKey, newMode.name);
  }
}