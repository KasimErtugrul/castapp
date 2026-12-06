// lib/presentations/ui/movie_detail/movie_detail_helpers.dart
// Film detayı ekranının biçimlendirme ve sabit yardımcıları.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/settings/settings_service.dart';
import '../../../data/models/movie_detail_model.dart';

/// Görsel (backdrop) üstü katmanlar: tema ne olursa olsun koyu zemin +
/// açık yazı kalmalı. Bu yüzden bunlar tema renginden bağımsız sabittir.
const Color movieImageScrim = Color(0xFF2D3133);
const Color movieOnImage = Color(0xFFEFF1F3);

String? movieImageUrl(String? path, {String size = 'w500'}) {
  if (path == null || path.trim().isEmpty) return null;
  final clean = path.startsWith('/') ? path : '/$path';
  final adjusted = SettingsService.adjustImageSize(size);
  return 'https://image.tmdb.org/t/p/$adjusted$clean';
}

String movieFormatDate(DateTime? date, {String pattern = 'd MMM yyyy'}) {
  if (date == null) return '—';
  return DateFormat(pattern).format(date);
}

String movieFormatRuntime(int? minutes) {
  if (minutes == null || minutes <= 0) return '—';
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) return '$minutes dk';
  if (mins == 0) return '$hours sa';
  return '$hours sa $mins dk';
}

String movieFormatCurrency(int? amount) {
  if (amount == null || amount <= 0) return 'Belirtilmemiş';
  return NumberFormat.currency(
    locale: 'tr_TR',
    symbol: '\$',
    decimalDigits: 0,
  ).format(amount);
}

String movieFormatInt(int? value) {
  if (value == null) return '0';
  return NumberFormat('#,##0', 'tr_TR').format(value);
}

String movieFormatDecimal(double? value, {int decimals = 1}) {
  if (value == null) return '0.0';
  return value.toStringAsFixed(decimals);
}

String personInitials(String? name) {
  final clean = (name ?? '').trim();
  if (clean.isEmpty) return '?';
  final parts = clean
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.length == 1) {
    return parts.first
        .substring(0, parts.first.length.clamp(1, 2))
        .toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// İlk geçerli (boş olmayan) yaş sınırı sertifikasını bulur.
String? findPrimaryCertification(List<Result> groups) {
  for (final g in groups) {
    final list = g.releaseDates ?? const <ReleaseDate>[];
    for (final r in list) {
      final c = r.certification?.trim();
      if (c != null && c.isNotEmpty) return c;
    }
  }
  return null;
}
