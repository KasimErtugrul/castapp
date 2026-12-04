// lib/presentations/ui/movie_detail/widgets/release_dates_section.dart
// "Vizyon Bilgileri" bölümü: ülke seçici pill + vizyon tarihi satırları.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';
import 'pill_segment.dart';

class MovieReleaseDatesSection extends StatelessWidget {
  const MovieReleaseDatesSection({
    super.key,
    required this.groups,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<Result> groups;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();

    final safeIndex = selectedIndex.clamp(0, groups.length - 1);
    final currentGroup = groups[safeIndex];
    final items = currentGroup.releaseDates ?? const <ReleaseDate>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vizyon Bilgileri',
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
            children: List.generate(groups.length, (index) {
              final code = groups[index].iso31661 ?? '—';
              return PillSegment(
                label: code,
                selected: index == safeIndex,
                onTap: () => onChanged(index),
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
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
          ),
          child: items.isEmpty
              ? Text(
                  'Bu bölge için vizyon detayı bulunmuyor.',
                  style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items.map((rd) {
                    final cert = rd.certification?.trim();
                    final descriptors = rd.descriptors ?? const <String>[];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${currentGroup.iso31661 ?? '—'} • Tip: ${rd.type ?? '—'}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: context.scheme.onSurface,
                                ),
                              ),
                              if (cert != null && cert.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.scheme.secondary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    cert,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color: context.scheme.onSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${movieFormatDate(rd.releaseDate, pattern: 'd MMMM yyyy')}${rd.iso6391 != null ? ' • Dil: ${rd.iso6391!.toUpperCase()}' : ''}${rd.note != null && rd.note!.trim().isNotEmpty ? ' • ${rd.note!.trim()}' : ''}',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                          if (descriptors.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: descriptors.map((d) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.scheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: context.scheme.onSurfaceVariant,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
