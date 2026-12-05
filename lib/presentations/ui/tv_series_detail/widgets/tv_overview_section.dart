// lib/presentations/ui/tv_series_detail/widgets/tv_overview_section.dart
// "Konu" bölümü: özet + orijinal dil / menşei ülke / konuşulan diller kartı.
// Film overview bölümünün diziye uyarlanmış hâli; ayrıca yaratıcılar satırı.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';

class TvOverviewSection extends StatelessWidget {
  const TvOverviewSection({
    super.key,
    required this.series,
    required this.originCountries,
    required this.spokenLangs,
  });

  final TvSeriesDetailModel series;
  final List<String> originCountries;
  final List<SpokenLanguage> spokenLangs;

  @override
  Widget build(BuildContext context) {
    final spokenText = spokenLangs.isEmpty
        ? '—'
        : spokenLangs
              .map((l) {
                final eng = l.englishName?.trim();
                final nat = l.name?.trim();
                if (eng != null &&
                    eng.isNotEmpty &&
                    nat != null &&
                    nat.isNotEmpty &&
                    eng != nat) {
                  return '$eng ($nat)';
                }
                return eng ?? nat ?? l.iso6391 ?? '—';
              })
              .join(' • ');

    final creators = series.createdBy ?? const <TvCreatedBy>[];
    final creatorText = creators.isEmpty
        ? null
        : creators.map((c) => c.name ?? '—').join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Konu',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          (series.overview?.trim().isNotEmpty == true)
              ? series.overview!.trim()
              : 'Özet bilgisi bulunmuyor.',
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: context.scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.scheme.outlineVariant.withValues(alpha: 0.40),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Orijinal Dil',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (series.originalLanguage?.trim().isNotEmpty == true)
                              ? series.originalLanguage!.toUpperCase()
                              : '—',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menşei Ülke',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          originCountries.isEmpty
                              ? '—'
                              : originCountries.join(', '),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                'Konuşulan Diller',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                spokenText,
                style: TextStyle(fontSize: 14, color: context.scheme.onSurface),
              ),
              if (creatorText != null) ...[
                const Divider(height: 20),
                Text(
                  'Yaratıcı(lar)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  creatorText,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
