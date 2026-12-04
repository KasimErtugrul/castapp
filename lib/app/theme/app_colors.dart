import 'package:flutter/material.dart';

/// Material [ColorScheme]'in karşılamadığı, uygulamaya özel anlamsal renkler.
///
/// Kullanım:
/// ```dart
/// final app = context.appColors;
/// Container(color: app.movieSurface);
/// ```
///
/// Genel yüzey / metin / kenarlık renkleri için `context.scheme` kullanın.
/// Bu sınıf yalnızca film-dizi ayrımı, rozet (chip) tonları ve puan yıldızı
/// gibi domain'e özel renkleri taşır.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.star,
    required this.movieSurface,
    required this.movieBorder,
    required this.movieBadgeBg,
    required this.movieBadgeFg,
    required this.seriesSurface,
    required this.seriesBorder,
    required this.seriesBadgeBg,
    required this.seriesBadgeFg,
    required this.infoBg,
    required this.infoFg,
    required this.successBg,
    required this.successFg,
    required this.warningBg,
    required this.warningFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.accentBg,
    required this.accentFg,
    required this.neutralBg,
    required this.neutralFg,
  });

  /// IMDb/TMDB puan yıldızı.
  final Color star;

  /// Film kartı: hafif sıcak (krem / amber) ton.
  final Color movieSurface;
  final Color movieBorder;
  final Color movieBadgeBg;
  final Color movieBadgeFg;

  /// Dizi kartı: hafif soğuk (mavi) ton.
  final Color seriesSurface;
  final Color seriesBorder;
  final Color seriesBadgeBg;
  final Color seriesBadgeFg;

  /// Rozet tonları (bg = zemin, fg = yazı/ikon).
  final Color infoBg;
  final Color infoFg;
  final Color successBg;
  final Color successFg;
  final Color warningBg;
  final Color warningFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color accentBg;
  final Color accentFg;
  final Color neutralBg;
  final Color neutralFg;

  // ---------------------------------------------------------------------------
  // Açık tema
  // ---------------------------------------------------------------------------
  static const AppColors light = AppColors(
    star: Color(0xFFF5A623),
    movieSurface: Color(0xFFFFFDF7),
    movieBorder: Color(0xFFF2E6C9),
    movieBadgeBg: Color(0xFFFFF0CC),
    movieBadgeFg: Color(0xFF9A5B00),
    seriesSurface: Color(0xFFF3F8FF),
    seriesBorder: Color(0xFFD6E6FA),
    seriesBadgeBg: Color(0xFFDCEBFF),
    seriesBadgeFg: Color(0xFF0D47A1),
    infoBg: Color(0xFFE3F0FF),
    infoFg: Color(0xFF1565C0),
    successBg: Color(0xFFE6F4EA),
    successFg: Color(0xFF2E7D32),
    warningBg: Color(0xFFFFF4E0),
    warningFg: Color(0xFFB26A00),
    dangerBg: Color(0xFFFDECEC),
    dangerFg: Color(0xFFC62828),
    accentBg: Color(0xFFEDE7F6),
    accentFg: Color(0xFF5E35B1),
    neutralBg: Color(0xFFEFEFF4),
    neutralFg: Color(0xFF555555),
  );

  // ---------------------------------------------------------------------------
  // Koyu tema
  // ---------------------------------------------------------------------------
  static const AppColors dark = AppColors(
    star: Color(0xFFFFB547),
    movieSurface: Color(0xFF211D14),
    movieBorder: Color(0xFF3A3220),
    movieBadgeBg: Color(0xFF4A3600),
    movieBadgeFg: Color(0xFFFFCB6B),
    seriesSurface: Color(0xFF131B2B),
    seriesBorder: Color(0xFF25334F),
    seriesBadgeBg: Color(0xFF1B2D55),
    seriesBadgeFg: Color(0xFFA9C4FF),
    infoBg: Color(0xFF1B2D55),
    infoFg: Color(0xFFA9C4FF),
    successBg: Color(0xFF16301F),
    successFg: Color(0xFF7FD99A),
    warningBg: Color(0xFF3A2A0B),
    warningFg: Color(0xFFFFB74D),
    dangerBg: Color(0xFF3D1A1A),
    dangerFg: Color(0xFFFF8A80),
    accentBg: Color(0xFF2A2142),
    accentFg: Color(0xFFC7B3FF),
    neutralBg: Color(0xFF272A2D),
    neutralFg: Color(0xFFC4C5D7),
  );

  @override
  AppColors copyWith({
    Color? star,
    Color? movieSurface,
    Color? movieBorder,
    Color? movieBadgeBg,
    Color? movieBadgeFg,
    Color? seriesSurface,
    Color? seriesBorder,
    Color? seriesBadgeBg,
    Color? seriesBadgeFg,
    Color? infoBg,
    Color? infoFg,
    Color? successBg,
    Color? successFg,
    Color? warningBg,
    Color? warningFg,
    Color? dangerBg,
    Color? dangerFg,
    Color? accentBg,
    Color? accentFg,
    Color? neutralBg,
    Color? neutralFg,
  }) {
    return AppColors(
      star: star ?? this.star,
      movieSurface: movieSurface ?? this.movieSurface,
      movieBorder: movieBorder ?? this.movieBorder,
      movieBadgeBg: movieBadgeBg ?? this.movieBadgeBg,
      movieBadgeFg: movieBadgeFg ?? this.movieBadgeFg,
      seriesSurface: seriesSurface ?? this.seriesSurface,
      seriesBorder: seriesBorder ?? this.seriesBorder,
      seriesBadgeBg: seriesBadgeBg ?? this.seriesBadgeBg,
      seriesBadgeFg: seriesBadgeFg ?? this.seriesBadgeFg,
      infoBg: infoBg ?? this.infoBg,
      infoFg: infoFg ?? this.infoFg,
      successBg: successBg ?? this.successBg,
      successFg: successFg ?? this.successFg,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerFg: dangerFg ?? this.dangerFg,
      accentBg: accentBg ?? this.accentBg,
      accentFg: accentFg ?? this.accentFg,
      neutralBg: neutralBg ?? this.neutralBg,
      neutralFg: neutralFg ?? this.neutralFg,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      star: l(star, other.star),
      movieSurface: l(movieSurface, other.movieSurface),
      movieBorder: l(movieBorder, other.movieBorder),
      movieBadgeBg: l(movieBadgeBg, other.movieBadgeBg),
      movieBadgeFg: l(movieBadgeFg, other.movieBadgeFg),
      seriesSurface: l(seriesSurface, other.seriesSurface),
      seriesBorder: l(seriesBorder, other.seriesBorder),
      seriesBadgeBg: l(seriesBadgeBg, other.seriesBadgeBg),
      seriesBadgeFg: l(seriesBadgeFg, other.seriesBadgeFg),
      infoBg: l(infoBg, other.infoBg),
      infoFg: l(infoFg, other.infoFg),
      successBg: l(successBg, other.successBg),
      successFg: l(successFg, other.successFg),
      warningBg: l(warningBg, other.warningBg),
      warningFg: l(warningFg, other.warningFg),
      dangerBg: l(dangerBg, other.dangerBg),
      dangerFg: l(dangerFg, other.dangerFg),
      accentBg: l(accentBg, other.accentBg),
      accentFg: l(accentFg, other.accentFg),
      neutralBg: l(neutralBg, other.neutralBg),
      neutralFg: l(neutralFg, other.neutralFg),
    );
  }
}
