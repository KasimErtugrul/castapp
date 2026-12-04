import 'package:flutter/material.dart';

import 'app_colors.dart';

/// `Theme.of(context)...` yazmadan temaya kısa yoldan erişim.
///
/// Not: GetX zaten `context.theme` ve `context.textTheme` tanımlıyor; çakışma
/// olmaması için burada farklı isimler (`scheme`, `appColors`) kullanıldı.
extension AppThemeContext on BuildContext {
  /// Material 3 renk şeması (yüzey, metin, kenarlık, primary...).
  ColorScheme get scheme => Theme.of(this).colorScheme;

  /// Uygulamaya özel anlamsal renkler (film/dizi tonu, rozetler, yıldız).
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
