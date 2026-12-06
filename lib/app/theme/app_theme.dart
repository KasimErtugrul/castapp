import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// CastApp tema tanımları (açık + koyu).
///
/// Marka renkleri: derin mavi (primary) ve kırmızı (secondary / vurgu).
/// Yüzeyler hafif mavi-gri bir alt tona sahip; koyu temada saf siyah yerine
/// aynı tonun koyu karşılığı kullanılır (OLED'de göz yormaz, kartlar ayrışır).
abstract final class AppTheme {
  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  /// AMOLED koyu tema: koyu şemanın yüzeyleri saf siyaha çekilmiş hâli.
  /// Ayarlar > Görünüm > "Saf siyah koyu tema" tercihiyle seçilir.
  static final ThemeData darkAmoled = _build(_darkAmoledScheme, AppColors.dark);

  // ---------------------------------------------------------------------------
  // Renk şemaları
  // ---------------------------------------------------------------------------
  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0037B0),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE1FF),
    onPrimaryContainer: Color(0xFF001551),
    secondary: Color(0xFFBB0112),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFDAD5),
    onSecondaryContainer: Color(0xFF410003),
    tertiary: Color(0xFF9A5B00),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFF0CC),
    onTertiaryContainer: Color(0xFF3A2200),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF7F9FB),
    onSurface: Color(0xFF191C1E),
    onSurfaceVariant: Color(0xFF434655),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF2F4F6),
    surfaceContainer: Color(0xFFECEEF0),
    surfaceContainerHigh: Color(0xFFE6E8EA),
    surfaceContainerHighest: Color(0xFFE0E3E5),
    surfaceDim: Color(0xFFD8DADC),
    surfaceBright: Color(0xFFF7F9FB),
    outline: Color(0xFF747687),
    outlineVariant: Color(0xFFC4C5D7),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2D3133),
    onInverseSurface: Color(0xFFEFF1F3),
    inversePrimary: Color(0xFFB7C4FF),
    surfaceTint: Color(0xFF0037B0),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFB7C4FF),
    onPrimary: Color(0xFF00227C),
    primaryContainer: Color(0xFF0037B0),
    onPrimaryContainer: Color(0xFFDCE1FF),
    secondary: Color(0xFFFFB4AB),
    onSecondary: Color(0xFF690006),
    secondaryContainer: Color(0xFF93000C),
    onSecondaryContainer: Color(0xFFFFDAD5),
    tertiary: Color(0xFFFFB95C),
    onTertiary: Color(0xFF462A00),
    tertiaryContainer: Color(0xFF663E00),
    onTertiaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF101315),
    onSurface: Color(0xFFE1E3E5),
    onSurfaceVariant: Color(0xFFC4C5D7),
    surfaceContainerLowest: Color(0xFF0B0E10),
    surfaceContainerLow: Color(0xFF191C1E),
    surfaceContainer: Color(0xFF1D2022),
    surfaceContainerHigh: Color(0xFF272A2D),
    surfaceContainerHighest: Color(0xFF323537),
    surfaceDim: Color(0xFF101315),
    surfaceBright: Color(0xFF363A3C),
    outline: Color(0xFF8E90A2),
    outlineVariant: Color(0xFF434655),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE1E3E5),
    onInverseSurface: Color(0xFF2D3133),
    inversePrimary: Color(0xFF0037B0),
    surfaceTint: Color(0xFFB7C4FF),
  );

  /// Koyu şemanın kopyası; yüzey renkleri saf siyah + gri tonlarına çekilir.
  /// Diğer renkler (primary, secondary...) koyu temayla aynıdır.
  static const ColorScheme _darkAmoledScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFB7C4FF),
    onPrimary: Color(0xFF00227C),
    primaryContainer: Color(0xFF0037B0),
    onPrimaryContainer: Color(0xFFDCE1FF),
    secondary: Color(0xFFFFB4AB),
    onSecondary: Color(0xFF690006),
    secondaryContainer: Color(0xFF93000C),
    onSecondaryContainer: Color(0xFFFFDAD5),
    tertiary: Color(0xFFFFB95C),
    onTertiary: Color(0xFF462A00),
    tertiaryContainer: Color(0xFF663E00),
    onTertiaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF000000),
    onSurface: Color(0xFFE1E3E5),
    onSurfaceVariant: Color(0xFFC4C5D7),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF0A0C0D),
    surfaceContainer: Color(0xFF0F1112),
    surfaceContainerHigh: Color(0xFF17191B),
    surfaceContainerHighest: Color(0xFF222426),
    surfaceDim: Color(0xFF000000),
    surfaceBright: Color(0xFF2A2D2F),
    outline: Color(0xFF8E90A2),
    outlineVariant: Color(0xFF313438),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE1E3E5),
    onInverseSurface: Color(0xFF2D3133),
    inversePrimary: Color(0xFF0037B0),
    surfaceTint: Color(0xFFB7C4FF),
  );

  // ---------------------------------------------------------------------------
  // ThemeData
  // ---------------------------------------------------------------------------
  static ThemeData _build(ColorScheme cs, AppColors ext) {
    final isDark = cs.brightness == Brightness.dark;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.surface,
      canvasColor: cs.surface,
      dividerColor: cs.outlineVariant,
      extensions: <ThemeExtension<dynamic>>[ext],

      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: cs.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(color: cs.onSurface),
        actionsIconTheme: IconThemeData(color: cs.onSurfaceVariant),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: cs.surface,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: cs.primary,
        unselectedLabelColor: cs.onSurfaceVariant,
        indicatorColor: cs.primary,
        dividerColor: cs.outlineVariant.withValues(alpha: 0.6),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        overlayColor: WidgetStatePropertyAll(
          cs.primary.withValues(alpha: 0.08),
        ),
      ),

      cardTheme: CardThemeData(
        color: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shadowColor: cs.shadow,
        elevation: 0,
        shape: cardShape,
      ),

      dividerTheme: DividerThemeData(
        color: cs.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerLow,
        selectedColor: cs.primaryContainer,
        disabledColor: cs.onSurface.withValues(alpha: 0.12),
        side: BorderSide(color: cs.outlineVariant),
        labelStyle: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          side: BorderSide(color: cs.outlineVariant),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerLow,
        hintStyle: TextStyle(color: cs.outline),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.error, width: 1.6),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: cs.surfaceContainerHighest,
        circularTrackColor: Colors.transparent,
      ),

      iconTheme: IconThemeData(color: cs.onSurfaceVariant),
      listTileTheme: ListTileThemeData(
        iconColor: cs.onSurfaceVariant,
        textColor: cs.onSurface,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: cs.inverseSurface,
        contentTextStyle: TextStyle(color: cs.onInverseSurface),
        actionTextColor: cs.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: cs.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: cs.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(color: cs.onInverseSurface, fontSize: 12),
      ),
    );
  }
}
