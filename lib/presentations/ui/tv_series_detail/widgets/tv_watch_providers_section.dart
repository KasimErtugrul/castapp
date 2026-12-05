// lib/presentations/ui/tv_series_detail/widgets/tv_watch_providers_section.dart
// "Nerede İzlenir" bölümü: ülke seçici pill + abonelik/kiralama/satın alma
// sağlayıcı logoları. TR varsa varsayılan olarak TR seçilir.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';
import '../../movie_detail/widgets/pill_segment.dart';

class TvWatchProvidersSection extends StatelessWidget {
  const TvWatchProvidersSection({
    super.key,
    required this.providers,
    required this.selectedCountryIndex,
    required this.onCountryChanged,
    this.onOpenExternalUrl,
  });

  final Map<String, TvProviderCountry> providers;
  final int selectedCountryIndex;
  final ValueChanged<int> onCountryChanged;

  /// Verilirse "JustWatch'ta Gör" bağlantısı bu callback ile açılır.
  final void Function(String url, String label)? onOpenExternalUrl;

  /// TR öncelikli, alfabetik ülke kodları.
  List<String> get countryCodes {
    final codes = providers.keys.toList()..sort();
    codes.remove('TR');
    return ['TR', ...codes];
  }

  @override
  Widget build(BuildContext context) {
    if (providers.isEmpty) return const SizedBox.shrink();

    final codes = countryCodes;
    final safeIndex = selectedCountryIndex.clamp(0, codes.length - 1);
    final code = codes[safeIndex];
    final country = providers[code] ?? TvProviderCountry();

    final flatrate = country.flatrate ?? const <TvProvider>[];
    final rent = country.rent ?? const <TvProvider>[];
    final buy = country.buy ?? const <TvProvider>[];

    final hasLink =
        country.link != null &&
        country.link!.trim().isNotEmpty &&
        onOpenExternalUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nerede İzlenir',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: PillSegmentGroup(
            children: List.generate(codes.length, (index) {
              return PillSegment(
                label: codes[index],
                selected: index == safeIndex,
                onTap: () => onCountryChanged(index),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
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
              if (flatrate.isEmpty && rent.isEmpty && buy.isEmpty)
                Text(
                  'Bu bölge için izleme sağlayıcısı bilgisi bulunmuyor.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                )
              else ...[
                if (flatrate.isNotEmpty)
                  _providerRow(context, label: 'Abonelik', providers: flatrate),
                if (rent.isNotEmpty) ...[
                  if (flatrate.isNotEmpty) const Divider(height: 16),
                  _providerRow(context, label: 'Kiralama', providers: rent),
                ],
                if (buy.isNotEmpty) ...[
                  if (flatrate.isNotEmpty || rent.isNotEmpty)
                    const Divider(height: 16),
                  _providerRow(context, label: 'Satın Alma', providers: buy),
                ],
              ],
              if (hasLink) ...[
                const Divider(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.scheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: const StadiumBorder(),
                      side: BorderSide(
                        color: context.scheme.outlineVariant.withValues(
                          alpha: 0.60,
                        ),
                      ),
                    ),
                    onPressed: () =>
                        onOpenExternalUrl!(country.link!.trim(), 'JustWatch'),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text(
                      'JustWatch ile Bu Bölgede Gör',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _providerRow(
    BuildContext context, {
    required String label,
    required List<TvProvider> providers,
  }) {
    final sorted = [...providers]
      ..sort(
        (a, b) => (a.displayPriority ?? 999).compareTo(b.displayPriority ?? 999),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: context.scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: sorted.map((provider) {
            final logo = movieImageUrl(provider.logoPath, size: 'w92');
            final name = provider.providerName ?? '—';

            return Tooltip(
              message: name,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: context.scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context.scheme.outlineVariant.withValues(
                          alpha: 0.50,
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: logo != null
                          ? Image.network(
                              logo,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _providerFallback(context, name),
                            )
                          : _providerFallback(context, name),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 56,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _providerFallback(BuildContext context, String name) {
    return Container(
      color: context.scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text(
        personInitials(name),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
