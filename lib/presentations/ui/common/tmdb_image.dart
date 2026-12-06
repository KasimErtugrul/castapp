// lib/presentations/ui/common/tmdb_image.dart
// Tüm uygulamada kullanılan TMDB görsel widget'ı ve URL yardımcısı.
import 'package:flutter/material.dart';

import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_extensions.dart';

const String tmdbImageBase = 'https://image.tmdb.org/t/p';

/// TMDB görsel yolunu tam URL'e çevirir. Boş/null yolda null döner.
/// Boyut, ayarlardaki görsel kalitesi tercihine göre uyarlanır
/// (Düşük: iki adet küçük boyut, Yüksek: iki adet büyük boyut).
String? tmdbImageUrl(String? path, {String size = 'w500'}) {
  if (path == null || path.trim().isEmpty) return null;
  final clean = path.startsWith('/') ? path : '/$path';
  final adjusted = SettingsService.adjustImageSize(size);
  return '$tmdbImageBase/$adjusted$clean';
}

/// TMDB görseli yükleyen, hata ve yükleme durumunda placeholder gösteren widget.
class TmdbImage extends StatelessWidget {
  const TmdbImage({
    super.key,
    required this.path,
    required this.size,
    required this.icon,
    this.fit = BoxFit.cover,
  });

  final String? path;
  final String size; // w185, w500, w780, ...
  final IconData icon;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(icon, color: context.scheme.outline),
    );

    final p = path?.trim();
    if (p == null || p.isEmpty) return placeholder;

    final formattedPath = p.startsWith('/') ? p : '/$p';
    final adjustedSize = SettingsService.adjustImageSize(size);
    return Image.network(
      '$tmdbImageBase/$adjustedSize$formattedPath',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(color: context.scheme.surfaceContainerHigh);
      },
    );
  }
}
