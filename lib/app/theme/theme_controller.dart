// lib/app/theme/theme_controller.dart
// Tema kontrolcüsü: mod (Sistem / Açık / Koyu) ve AMOLED (saf siyah)
// tercihi. İki tercih de cihazda kalıcı olarak saklanır; AMOLED seçimi
// yalnızca koyu tema kullanılıyorken fark yaratır.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _prefsKey = 'theme_mode';
  static const String _prefsAmoledKey = 'theme_amoled';

  final Rx<ThemeMode> mode = ThemeMode.system.obs;

  /// Koyu temada yüzeyler saf siyaha çekilsin mi (AMOLED)?
  final RxBool amoled = false.obs;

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
    amoled.value = _prefs!.getBool(_prefsAmoledKey) ?? false;
  }

  Future<void> setMode(ThemeMode newMode) async {
    if (mode.value == newMode) return;
    mode.value = newMode;
    Get.changeThemeMode(newMode);
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_prefsKey, newMode.name);
  }

  /// AMOLED tercihini kaydeder. main.dart'taki Obx sayesinde GetMaterialApp
  /// yeniden kurulur ve darkTheme anında değişir.
  Future<void> setAmoled(bool value) async {
    if (amoled.value == value) return;
    amoled.value = value;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_prefsAmoledKey, value);
  }
}
