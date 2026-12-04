// lib/presentations/ui/movie_detail/widgets/production_section.dart
// "Gişe ve Yapım" bölümü: bütçe/hasılat + yapım şirketleri + ülkeler.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

class MovieProductionSection extends StatelessWidget {
  const MovieProductionSection({
    super.key,
    required this.movie,
    required this.companies,
    required this.countries,
  });

  final MovieDetailModel movie;
  final List<ProductionCompany> companies;
  final List<ProductionCountry> countries;

  @override
  Widget build(BuildContext context) {
    final countrySummary = countries.isEmpty
        ? null
        : countries
              .map((c) => '${c.name ?? '—'} (${c.iso31661 ?? '—'})')
              .join(' • ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gişe ve Yapım',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Container(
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
                    Text(
                      'Bütçe',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movieFormatCurrency(movie.budget),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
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
                    Text(
                      'Hasılat',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movieFormatCurrency(movie.revenue),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
              Text(
                'Yapım Şirketleri',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (companies.isEmpty)
                Text(
                  'Yapım şirketi bilgisi yok.',
                  style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                )
              else
                ...List.generate(companies.length, (i) {
                  final comp = companies[i];
                  final logo = movieImageUrl(comp.logoPath, size: 'w185');
                  final isLast = i == companies.length - 1;

                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(
                              bottom: BorderSide(
                                color: context.scheme.outlineVariant.withValues(alpha: 0.30),
                              ),
                            ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: context.scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: logo != null
                              ? Image.network(
                                  logo,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.apartment,
                                    size: 16,
                                    color: context.scheme.primary,
                                  ),
                                )
                              : Icon(
                                  Icons.apartment,
                                  size: 16,
                                  color: context.scheme.primary,
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            comp.name ?? '—',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          comp.originCountry ?? '—',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              if (countrySummary != null) ...[
                const Divider(height: 16),
                Text(
                  'Ülkeler: $countrySummary',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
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
