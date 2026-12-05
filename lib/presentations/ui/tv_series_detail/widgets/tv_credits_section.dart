// lib/presentations/ui/tv_series_detail/widgets/tv_credits_section.dart
// "Kadro" bölümü: Oyuncular / Ekip sekmesi + yatay kişi kartları listesi.
// Dizide aggregate_credits kullanılır: her oyuncunun rolleri ve bölüm
// sayıları gelir; ekip üyesinin görevleri (jobs) bölüm sayısıyla gelir.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';
import '../../movie_detail/widgets/credits_section.dart' show PersonInitialBox;
import '../../movie_detail/widgets/pill_segment.dart';

class TvCreditsSection extends StatelessWidget {
  const TvCreditsSection({
    super.key,
    required this.castList,
    required this.crewList,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onPersonTap,
  });

  final List<TvAggregateCast> castList;
  final List<TvAggregateCrew> crewList;
  final int selectedTab; // 0: Oyuncular, 1: Ekip
  final ValueChanged<int> onTabChanged;
  final void Function(TvAggregateCast person) onPersonTap;

  String _rolesSummary(TvAggregateCast person) {
    final roles = person.roles ?? const <TvRole>[];
    if (roles.isEmpty) return '—';
    final first = roles.first.character?.trim();
    final extra = roles.length > 1 ? ' +${roles.length - 1}' : '';
    final character = (first != null && first.isNotEmpty) ? first : '—';
    return '$character$extra';
  }

  String _jobsSummary(TvAggregateCrew person) {
    final jobs = person.jobs ?? const <TvJob>[];
    if (jobs.isEmpty) return person.department ?? '—';
    final first = jobs.first.job?.trim();
    final extra = jobs.length > 1 ? ' +${jobs.length - 1}' : '';
    return '${(first != null && first.isNotEmpty) ? first : '—'}$extra';
  }

  @override
  Widget build(BuildContext context) {
    final isCast = selectedTab == 0;
    final castCount = castList.length;
    final crewCount = crewList.length;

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
                  label: 'Oyuncular ($castCount)',
                  selected: selectedTab == 0,
                  onTap: () => onTabChanged(0),
                ),
                PillSegment(
                  label: 'Ekip ($crewCount)',
                  selected: selectedTab == 1,
                  onTap: () => onTabChanged(1),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isCast)
          _CastList(
            castList: castList,
            rolesSummary: _rolesSummary,
            onPersonTap: onPersonTap,
          )
        else
          _CrewList(crewList: crewList, jobsSummary: _jobsSummary),
      ],
    );
  }
}

class _CastList extends StatelessWidget {
  const _CastList({
    required this.castList,
    required this.rolesSummary,
    required this.onPersonTap,
  });

  final List<TvAggregateCast> castList;
  final String Function(TvAggregateCast) rolesSummary;
  final void Function(TvAggregateCast person) onPersonTap;

  @override
  Widget build(BuildContext context) {
    if (castList.isEmpty) {
      return _emptyBox(context, 'Oyuncu bilgisi bulunmuyor.');
    }

    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: castList.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = castList[index];
          final avatar = movieImageUrl(person.profilePath, size: 'w185');
          final name = person.name ?? person.originalName ?? '—';
          final episodeCount =
              person.totalEpisodeCount ??
              person.roles?.first.totalEpisodeCount ??
              person.roles?.first.episodeCount;
          final metaLine =
              'Bölüm: ${episodeCount != null ? movieFormatInt(episodeCount) : '—'}'
              '${person.order != null ? ' • #${person.order}' : ''}';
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
                            rolesSummary(person),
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
    );
  }
}

class _CrewList extends StatelessWidget {
  const _CrewList({required this.crewList, required this.jobsSummary});

  final List<TvAggregateCrew> crewList;
  final String Function(TvAggregateCrew) jobsSummary;

  @override
  Widget build(BuildContext context) {
    if (crewList.isEmpty) {
      return _emptyBox(context, 'Ekip bilgisi bulunmuyor.');
    }

    return SizedBox(
      height: 232,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: crewList.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = crewList[index];
          final avatar = movieImageUrl(person.profilePath, size: 'w185');
          final name = person.name ?? person.originalName ?? '—';
          final department =
              person.department ?? person.knownForDepartment ?? 'Ekip';
          final episodeCount =
              person.totalEpisodeCount ??
              person.jobs?.first.totalEpisodeCount ??
              person.jobs?.first.episodeCount;
          final metaLine =
              'Bölüm: ${episodeCount != null ? movieFormatInt(episodeCount) : '—'}';

          return Container(
            width: 144,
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
                SizedBox(
                  height: 136,
                  width: double.infinity,
                  child: avatar != null
                      ? Image.network(
                          avatar,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => PersonInitialBox(name: name),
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
                        jobsSummary(person),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$department • $metaLine',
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
          );
        },
      ),
    );
  }
}

Widget _emptyBox(BuildContext context, String text) {
  return Container(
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
      text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 13, color: context.scheme.onSurfaceVariant),
    ),
  );
}
