// lib/presentations/ui/movie_detail/widgets/overview_section.dart
// "Konu" bölümü: özet + orijinal dil / menşei ülke / konuşulan diller kartı.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';

class MovieOverviewSection extends StatelessWidget {
  const MovieOverviewSection({
    super.key,
    required this.movie,
    required this.originCountries,
    required this.spokenLangs,
  });

  final MovieDetailModel movie;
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
          (movie.overview?.trim().isNotEmpty == true)
              ? movie.overview!.trim()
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
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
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
                          (movie.originalLanguage?.trim().isNotEmpty == true)
                              ? movie.originalLanguage!.toUpperCase()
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
            ],
          ),
        ),
      ],
    );
  }
}
