// lib/presentations/ui/tv_season_detail/widgets/tv_season_detail_body.dart
// Sezon detayı gövdesi: hero + özet + bölümler + kadro + medya + sağlayıcılar
// + dış bağlantılar. Dizi detayı gövdesiyle aynı düzen.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_season_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/widgets/media_section.dart';
import '../../movie_detail/widgets/tags_links_section.dart';
import '../../tv_series_detail/widgets/tv_credits_section.dart';
import '../../tv_series_detail/widgets/tv_watch_providers_section.dart';
import 'tv_season_episodes_section.dart';
import 'tv_season_hero_section.dart';

class TvSeasonDetailBody extends StatelessWidget {
  const TvSeasonDetailBody({
    super.key,
    required this.season,
    required this.videos,
    required this.displayTitle,
    required this.heroTitleKey,
    this.seriesId,
    required this.selectedCreditTab,
    required this.selectedMediaTab,
    required this.selectedProviderCountryIndex,
    required this.onCreditTabChanged,
    required this.onMediaTabChanged,
    required this.onProviderCountryChanged,
    required this.onPersonTap,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPlayVideo,
  });

  final TvSeasonDetailModel season;

  /// Bölüm kartlarından bölüm detayına geçiş için dizi id'si (isteğe bağlı;
  /// verilirse bölüm kartlarında "bölüm detayına git" oku gösterilir).
  final int? seriesId;

  /// Medya "Videolar" sekmesinde gösterilecek liste (TMDB videos.results).
  final List<MovieDetailResult> videos;
  final String displayTitle;
  final Key? heroTitleKey;
  final int selectedCreditTab; // 0: Oyuncular, 1: Ekip
  final int selectedMediaTab; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  final int selectedProviderCountryIndex;
  final ValueChanged<int> onCreditTabChanged;
  final ValueChanged<int> onMediaTabChanged;
  final ValueChanged<int> onProviderCountryChanged;

  final VoidCallback? onWatchTrailer;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine
  /// uygulama içi oynatıcı sayfası açılır.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName) onPersonTap;

  /// Aggregate credits yoksa normal credits'i aynı yapıya çevirir.
  List<TvAggregateCast> _resolveCast() {
    final aggregate = season.aggregateCredits?.cast;
    if (aggregate != null && aggregate.isNotEmpty) return aggregate;

    return (season.credits?.cast ?? const <Cast>[]).map((c) {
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
  }

  /// Aggregate crew yoksa credits crew + sezonun kendi `crew` listesini
  /// aynı yapıya çevirir.
  List<TvAggregateCrew> _resolveCrew() {
    final aggregate = season.aggregateCredits?.crew;
    if (aggregate != null && aggregate.isNotEmpty) return aggregate;

    final fromCredits = (season.credits?.crew ?? const <Cast>[]).map((c) {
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

    // Sezon yanıtının üst düzey `crew` listesi (department/job bazlı).
    return (season.crew ?? const <TvSeasonCrewMember>[]).map((c) {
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
    final posters = season.images?.posters ?? const <Backdrop>[];
    final overview = season.overview?.trim() ?? '';
    final episodes = season.episodes ?? const <TvSeasonEpisode>[];
    final providerResults = season.watchProviders?.results;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TvSeasonHeroSection(
          season: season,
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
              TvSeasonEpisodesSection(
                episodes: episodes,
                seriesId: seriesId,
                seasonNumber: season.seasonNumber,
              ),
              const SizedBox(height: 24),
              MovieMediaSection(
                backdrops: const <Backdrop>[],
                posters: posters,
                logos: const <Backdrop>[],
                videos: videos,
                selectedTab: selectedMediaTab,
                onTabChanged: onMediaTabChanged,
                onOpenExternalUrl: onOpenExternalUrl,
                onPlayVideo: onPlayVideo,
              ),
              const SizedBox(height: 24),
              if (providerResults != null && providerResults.isNotEmpty) ...[
                TvWatchProvidersSection(
                  providers: providerResults,
                  selectedCountryIndex: selectedProviderCountryIndex,
                  onCountryChanged: onProviderCountryChanged,
                  onOpenExternalUrl: onOpenExternalUrl,
                ),
                const SizedBox(height: 24),
              ],
              MovieTagsLinksSection(
                keywords: const <Genre>[],
                homepage: null,
                externalIds: season.externalIds,
                onOpenExternalUrl: onOpenExternalUrl,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
