// lib/presentations/ui/movie_detail/widgets/credits_section.dart
// "Kadro" bölümü: Oyuncular / Ekip sekmesi + yatay kişi kartları listesi.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';
import 'pill_segment.dart';

class MovieCreditsSection extends StatelessWidget {
  const MovieCreditsSection({
    super.key,
    required this.castList,
    required this.crewList,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onPersonTap,
  });

  final List<Cast> castList;
  final List<Cast> crewList;
  final int selectedTab; // 0: Oyuncular, 1: Ekip
  final ValueChanged<int> onTabChanged;
  final void Function(Cast person) onPersonTap;

  @override
  Widget build(BuildContext context) {
    final isCast = selectedTab == 0;
    final list = isCast ? castList : crewList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kadro',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
            PillSegmentGroup(
              children: [
                PillSegment(
                  label: 'Oyuncular (${castList.length})',
                  selected: selectedTab == 0,
                  onTap: () => onTabChanged(0),
                ),
                PillSegment(
                  label: 'Ekip (${crewList.length})',
                  selected: selectedTab == 1,
                  onTap: () => onTabChanged(1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.scheme.outlineVariant.withValues(alpha: 0.40),
              ),
            ),
            child: Text(
              isCast
                  ? 'Oyuncu bilgisi bulunmuyor.'
                  : 'Ekip bilgisi bulunmuyor.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.scheme.onSurfaceVariant),
            ),
          )
        else
          SizedBox(
            height: 232,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final person = list[index];
                final avatar = movieImageUrl(person.profilePath, size: 'w185');
                final name = person.name ?? person.originalName ?? '—';
                final roleOrJob = isCast
                    ? (person.character ?? '—')
                    : (person.job ?? person.department ?? '—');
                final metaLine = isCast
                    ? '${person.knownForDepartment ?? 'Oyunculuk'}${person.order != null ? ' • #${person.order}' : ''}'
                    : (person.department ??
                          person.knownForDepartment ??
                          'Ekip');
                final canOpenPerson = person.id != null;

                return Material(
                  color: context.scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: canOpenPerson ? () => onPersonTap(person) : null,
                    child: Container(
                      width: 144,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.scheme.outlineVariant.withValues(alpha: 0.40),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 136,
                            width: double.infinity,
                            child: avatar != null
                                ? Image.network(
                                    avatar,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        PersonInitialBox(name: name),
                                  )
                                : PersonInitialBox(name: name),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: context.scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  roleOrJob,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  metaLine,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Profil fotoğrafı yüklenemeyen kişiler için baş harf kutusu.
class PersonInitialBox extends StatelessWidget {
  const PersonInitialBox({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text(
        personInitials(name),
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
