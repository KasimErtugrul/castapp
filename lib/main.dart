import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/bindings/person_list_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/settings/settings_service.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_controller.dart';
import 'app/utils/page_history_service.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting();
  Intl.defaultLocale = 'tr_TR';

  await Supabase.initialize(
    url: 'https://uhgtwbszmezrfugfjboq.supabase.co',
    publishableKey: 'sb_publishable_46d5hyrBob1VpPgCivELUw_dbp-Dlne',
  );

  // Kullanıcının kayıtlı tema tercihini (Sistem / Açık / Koyu) yükle.
final themeController = await ThemeController.init();

// Ayarlar servisi: tüm tercihler Rx + shared_preferences kalıcılığıyla
// buradan tüm uygulamaya açılır.
await SettingsService.init();

// "Açık Sayfalar" (recents) servisi: Navigator stack'ini izler.
final pageHistoryService = Get.put(PageHistoryService(), permanent: true);

runApp(
  MyApp(
    initialThemeMode: themeController.mode.value,
    navigatorObservers: [PageHistoryObserver(pageHistoryService)],
  ),
);
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.navigatorObservers = const <NavigatorObserver>[],
  });

  final ThemeMode initialThemeMode;
  final List<NavigatorObserver> navigatorObservers;

  @override
  Widget build(BuildContext context) {
    // Tema kontrolcüsü varsa mod ve AMOLED tercihi reaktif izlenir:
    // ayarlar sayfasındaki değişiklikler anında tüm uygulamaya yansır.
    final themeCtrl = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : null;
    if (themeCtrl == null) {
      return _materialApp(
        themeMode: initialThemeMode,
        darkTheme: AppTheme.dark,
      );
    }
    return Obx(
      () => _materialApp(
        themeMode: themeCtrl.mode.value,
        darkTheme: themeCtrl.amoled.value
            ? AppTheme.darkAmoled
            : AppTheme.dark,
      ),
    );
  }

  Widget _materialApp({
    required ThemeMode themeMode,
    required ThemeData darkTheme,
  }) {
    return GetMaterialApp(
      title: 'CastApp',
      debugShowCheckedModeBanner: false,
      initialBinding: PersonListBindings(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      navigatorObservers: navigatorObservers,
      locale: const Locale('tr', 'TR'),
      fallbackLocale: const Locale('en', 'US'),
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: darkTheme,
      themeMode: themeMode,
    );
  }
}
