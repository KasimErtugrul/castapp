// lib/presentations/ui/tv_episode_detail/widgets/tv_episode_detail_body.dart
// Bölüm detayı gövdesi: hero + özet + kadro + konuk oyuncular + medya +
// dış bağlantılar. Sezon detayı gövdesiyle aynı düzen.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_episode_detail_model.dart';
import '../../../../data/models/tv_season_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/widgets/media_section.dart';
import '../../movie_detail/widgets/tags_links_section.dart';
import '../../tv_series_detail/widgets/tv_credits_section.dart';
import 'tv_episode_hero_section.dart';

class TvEpisodeDetailBody extends StatelessWidget {
  const TvEpisodeDetailBody({
    super.key,
    required this.episode,
    required this.videos,
    required this.displayTitle,
    required this.heroTitleKey,
    required this.selectedCreditTab,
    required this.selectedMediaTab,
    required this.onCreditTabChanged,
    required this.onMediaTabChanged,
    required this.onPersonTap,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPlayVideo,
  });

  final TvEpisodeDetailModel episode;

  /// Medya "Videolar" sekmesinde gösterilecek liste (TMDB videos.results).
  final List<MovieDetailResult> videos;
  final String displayTitle;
  final Key? heroTitleKey;
  final int selectedCreditTab; // 0: Oyuncular, 1: Ekip
  final int selectedMediaTab; // 0: Kareler, 3: Videolar
  final ValueChanged<int> onCreditTabChanged;
  final ValueChanged<int> onMediaTabChanged;

  final VoidCallback? onWatchTrailer;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine
  /// uygulama içi oynatıcı sayfası açılır.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName) onPersonTap;

  /// Episode credits cast + guest_stars'ı TvAggregateCast yapısına çevirir
  /// (TvCreditsSection aggregate yapı bekler; bölüm ucu normal credits döner).
  List<TvAggregateCast> _resolveCast() {
    final fromCredits = (episode.credits?.cast ?? const <Cast>[]).map((c) {
      return TvAggregateCast(
        adult: c.adult,
        gender: c.gender,
        id: c.id,
        knownForDepartment: c.knownForDepartment,
        name: c.name,
        originalName: c.originalName,
        popularity: c.popularity,
        profilePath: c.profilePath,
        order: c.order,
        roles: c.character == null
            ? const <TvRole>[]
            : <TvRole>[
                TvRole(creditId: c.creditId, character: c.character),
              ],
      );
    }).toList();

    // Konuk oyuncular kadro listesinin sonuna eklenir.
    final guests = (episode.guestStars ?? const <TvSeasonGuestStar>[]).map((g) {
      return TvAggregateCast(
        adult: g.adult,
        gender: g.gender,
        id: g.id,
        knownForDepartment: g.knownForDepartment,
        name: g.name,
        originalName: g.originalName,
        popularity: g.popularity,
        profilePath: g.profilePath,
        order: g.order,
        roles: g.character == null
            ? const <TvRole>[]
            : <TvRole>[
                TvRole(creditId: g.creditId, character: g.character),
              ],
      );
    }).toList();

    return [...fromCredits, ...guests];
  }

  /// Credits crew + bölüm yanıtının üst düzey `crew` listesini
  /// aynı yapıya çevirir.
  List<TvAggregateCrew> _resolveCrew() {
    final fromCredits = (episode.credits?.crew ?? const <Cast>[]).map((c) {
      return TvAggregateCrew(
        adult: c.adult,
        gender: c.gender,
        id: c.id,
        knownForDepartment: c.knownForDepartment,
        name: c.name,
        originalName: c.originalName,
        popularity: c.popularity,
        profilePath: c.profilePath,
        department: c.department,
        jobs: c.job == null
            ? const <TvJob>[]
            : <TvJob>[
                TvJob(
                  creditId: c.creditId,
                  job: c.job,
                  department: c.department,
                ),
              ],
      );
    }).toList();

    if (fromCredits.isNotEmpty) return fromCredits;

    // Bölüm yanıtının üst düzey `crew` listesi (department/job bazlı).
    return (episode.crew ?? const <TvSeasonCrewMember>[]).map((c) {
      return TvAggregateCrew(
        adult: c.adult,
        gender: c.gender,
        id: c.id,
        knownForDepartment: c.knownForDepartment,
        name: c.name,
        originalName: c.originalName,
        popularity: c.popularity,
        profilePath: c.profilePath,
        department: c.department,
        jobs: (c.job == null && c.department == null)
            ? const <TvJob>[]
            : <TvJob>[
                TvJob(
                  creditId: c.creditId,
                  job: c.job,
                  department: c.department,
                ),
              ],
      );
    }).toList();
  }

  void _handleCreditPersonTap(TvAggregateCast person) {
    final id = person.id;
    if (id == null) return;
    final name = (person.name?.trim().isNotEmpty == true)
        ? person.name!.trim()
        : person.originalName?.trim();
    onPersonTap(id, name);
  }

  @override
  Widget build(BuildContext context) {
    final stills = episode.images?.stills ?? const <Backdrop>[];
    final overview = episode.overview?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TvEpisodeHeroSection(
          episode: episode,
          displayTitle: displayTitle,
          heroTitleKey: heroTitleKey,
          onWatchTrailer: onWatchTrailer,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (overview.isNotEmpty) ...[
                Text(
                  'Özet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  overview,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
              ],
              TvCreditsSection(
                castList: _resolveCast(),
                crewList: _resolveCrew(),
                selectedTab: selectedCreditTab,
                onTabChanged: onCreditTabChanged,
                onPersonTap: _handleCreditPersonTap,
              ),
              const SizedBox(height: 24),
              MovieMediaSection(
                backdrops: stills,
                posters: const <Backdrop>[],
                logos: const <Backdrop>[],
                videos: videos,
                selectedTab: selectedMediaTab,
                onTabChanged: onMediaTabChanged,
                onOpenExternalUrl: onOpenExternalUrl,
                onPlayVideo: onPlayVideo,
              ),
              const SizedBox(height: 24),
              MovieTagsLinksSection(
                keywords: const <Genre>[],
                homepage: null,
                externalIds: episode.externalIds,
                onOpenExternalUrl: onOpenExternalUrl,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
