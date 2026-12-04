import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/bindings/person_list_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_controller.dart';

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
runApp(MyApp(initialThemeMode: themeController.mode.value));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialThemeMode = ThemeMode.system});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CastApp',
      debugShowCheckedModeBanner: false,
      initialBinding: PersonListBindings(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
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
      darkTheme: AppTheme.dark,
      themeMode: initialThemeMode,
    );
  }
}