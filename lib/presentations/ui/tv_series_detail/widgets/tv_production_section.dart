// lib/presentations/ui/tv_series_detail/widgets/tv_production_section.dart
// "Yapım ve Yayın" bölümü: yayın ağları (networks) + yapım şirketleri +
// ülkeler. Filmdeki "Gişe ve Yapım" bölümünün diziye uyarlanmış hâli
// (bütçe/hasılat yerine ağlar gelir).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvProductionSection extends StatelessWidget {
  const TvProductionSection({
    super.key,
    required this.networks,
    required this.companies,
    required this.countries,
  });

  final List<TvNetwork> networks;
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
          'Yapım ve Yayın',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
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
              Text(
                'Yayın Ağları',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (networks.isEmpty)
                Text(
                  'Yayın ağı bilgisi yok.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                )
              else
                ...List.generate(networks.length, (i) {
                  final net = networks[i];
                  final logo = movieImageUrl(net.logoPath, size: 'w185');
                  final isLast = i == networks.length - 1;

                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(
                              bottom: BorderSide(
                                color: context.scheme.outlineVariant
                                    .withValues(alpha: 0.30),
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
                                    Icons.live_tv_outlined,
                                    size: 16,
                                    color: context.scheme.primary,
                                  ),
                                )
                              : Icon(
                                  Icons.live_tv_outlined,
                                  size: 16,
                                  color: context.scheme.primary,
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            net.name ?? '—',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          net.originCountry ?? '—',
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
              if (companies.isNotEmpty) ...[
                const Divider(height: 16),
                Text(
                  'Yapım Şirketleri',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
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
                                color: context.scheme.outlineVariant
                                    .withValues(alpha: 0.30),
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
              ],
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
