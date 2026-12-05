// lib/presentations/ui/tv_series_detail/widgets/tv_series_detail_body.dart
// Dizi detayı gövdesi: tüm bölümleri sıralı şekilde birleştirir.
// Medya ve Etiketler bölümleri film detayındaki paylaşılan widget'larla
// (MovieMediaSection / MovieTagsLinksSection) çizilir.
import 'package:flutter/material.dart';

import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/widgets/media_section.dart';
import '../../movie_detail/widgets/tags_links_section.dart';
import 'tv_credits_section.dart';
import 'tv_episode_groups_section.dart';
import 'tv_episodes_section.dart';
import 'tv_hero_section.dart';
import 'tv_overview_section.dart';
import 'tv_production_section.dart';
import 'tv_seasons_section.dart';
import 'tv_watch_providers_section.dart';

class TvSeriesDetailBody extends StatelessWidget {
  const TvSeriesDetailBody({
    super.key,
    required this.series,
    required this.videos,
    required this.displayTitle,
    required this.heroTitleKey,
    required this.selectedCreditTab,
    required this.selectedMediaTab,
    required this.selectedProviderCountryIndex,
    required this.onCreditTabChanged,
    required this.onMediaTabChanged,
    required this.onProviderCountryChanged,
    required this.onPersonTap,
    this.onSeasonTap,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPlayVideo,
  });

  final TvSeriesDetailModel series;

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
  final void Function(TvAggregateCast person) onPersonTap;

  /// Verilirse sezon kartına basınca çağrılır (sezon detay sayfasına geçiş).
  final void Function(TvSeason season)? onSeasonTap;

  /// Aggregate credits yoksa normal credits'i aynı yapıya çevirir.
  List<TvAggregateCast> _resolveCast() {
    final aggregate = series.aggregateCredits?.cast;
    if (aggregate != null && aggregate.isNotEmpty) return aggregate;

    return (series.credits?.cast ?? const <Cast>[]).map((c) {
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

  List<TvAggregateCrew> _resolveCrew() {
    final aggregate = series.aggregateCredits?.crew;
    if (aggregate != null && aggregate.isNotEmpty) return aggregate;

    return (series.credits?.crew ?? const <Cast>[]).map((c) {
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
  }

  @override
  Widget build(BuildContext context) {
    final backdrops = series.images?.backdrops ?? const <Backdrop>[];
    final posters = series.images?.posters ?? const <Backdrop>[];
    final logos = series.images?.logos ?? const <Backdrop>[];
    final originCountries = series.originCountry ?? const <String>[];
    final spokenLangs = series.spokenLanguages ?? const <SpokenLanguage>[];
    final companies = series.productionCompanies ?? const <ProductionCompany>[];
    final countries = series.productionCountries ?? const <ProductionCountry>[];
    final networks = series.networks ?? const <TvNetwork>[];
    final seasons = series.seasons ?? const <TvSeason>[];
    final keywords = series.keywords?.keywords ?? const <Genre>[];
    final providerResults = series.watchProviders?.results;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TvHeroSection(
          series: series,
          displayTitle: displayTitle,
          heroTitleKey: heroTitleKey,
          onWatchTrailer: onWatchTrailer,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TvOverviewSection(
                series: series,
                originCountries: originCountries,
                spokenLangs: spokenLangs,
              ),
              const SizedBox(height: 24),
              TvCreditsSection(
                castList: _resolveCast(),
                crewList: _resolveCrew(),
                selectedTab: selectedCreditTab,
                onTabChanged: onCreditTabChanged,
                onPersonTap: onPersonTap,
              ),
              const SizedBox(height: 24),
              TvSeasonsSection(
                seasons: seasons,
                onSeasonTap: onSeasonTap,
              ),
              const SizedBox(height: 24),
              MovieMediaSection(
                backdrops: backdrops,
                posters: posters,
                logos: logos,
                videos: videos,
                selectedTab: selectedMediaTab,
                onTabChanged: onMediaTabChanged,
                onOpenExternalUrl: onOpenExternalUrl,
                onPlayVideo: onPlayVideo,
              ),
              const SizedBox(height: 24),
              TvEpisodesSection(
                lastEpisode: series.lastEpisodeToAir,
                nextEpisode: series.nextEpisodeToAir,
              ),
              const SizedBox(height: 24),
              TvProductionSection(
                networks: networks,
                companies: companies,
                countries: countries,
              ),
              const SizedBox(height: 24),
              TvEpisodeGroupsSection(
                groups: series.episodeGroups?.results ?? const <TvEpisodeGroupSummary>[],
              ),
              const SizedBox(height: 24),
              if (providerResults != null && providerResults.isNotEmpty)
                TvWatchProvidersSection(
                  providers: providerResults,
                  selectedCountryIndex: selectedProviderCountryIndex,
                  onCountryChanged: onProviderCountryChanged,
                  onOpenExternalUrl: onOpenExternalUrl,
                ),
              if (providerResults != null && providerResults.isNotEmpty)
                const SizedBox(height: 24),
              MovieTagsLinksSection(
                keywords: keywords,
                homepage: series.homepage,
                externalIds: series.externalIds,
                onOpenExternalUrl: onOpenExternalUrl,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
