// lib/presentations/ui/movie_detail/widgets/movie_detail_body.dart
// Film detayı gövdesi: tüm bölümleri sıralı şekilde birleştirir.
import 'package:flutter/material.dart';

import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';
import 'analysis_section.dart';
import 'collection_section.dart';
import 'credits_section.dart';
import 'hero_section.dart';
import 'media_section.dart';
import 'overview_section.dart';
import 'production_section.dart';
import 'release_dates_section.dart';
import 'tags_links_section.dart';

class MovieDetailBody extends StatelessWidget {
  const MovieDetailBody({
    super.key,
    required this.movie,
    required this.videos,
    required this.displayTitle,
    required this.heroTitleKey,
    required this.selectedCreditTab,
    required this.selectedMediaTab,
    required this.selectedReleaseCountryIndex,
    required this.onCreditTabChanged,
    required this.onMediaTabChanged,
    required this.onReleaseCountryChanged,
    required this.onPersonTap,
    this.onWatchTrailer,
    this.onExploreCollection,
    this.onOpenExternalUrl,
    this.onPlayVideo,
    this.onGenreTap,
    this.onAnalyze,
  });

  final MovieDetailModel movie;
  /// Medya "Videolar" sekmesinde gösterilecek birleşik liste
  /// (controller.combinedVideos: önce TR, sonra diğer diller).
  final List<MovieDetailResult> videos;
  final String displayTitle;
  final Key? heroTitleKey;
  final int selectedCreditTab; // 0: Oyuncular, 1: Ekip
  final int selectedMediaTab; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  final int selectedReleaseCountryIndex;
  final ValueChanged<int> onCreditTabChanged;
  final ValueChanged<int> onMediaTabChanged;
  final ValueChanged<int> onReleaseCountryChanged;
  final VoidCallback? onWatchTrailer;
  final void Function(int collectionId, String? collectionName)?
  onExploreCollection;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine
  /// uygulama içi oynatıcı sayfası açılır.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(Cast person) onPersonTap;

  /// Verilirse tür kartına basınca tür filmleri sayfası açılır.
  final void Function(Genre genre)? onGenreTap;

  /// Verilirse "Psikoteknik Analiz" kartı + "Analiz Yap" butonu gösterilir.
  final VoidCallback? onAnalyze;

  @override
  Widget build(BuildContext context) {
    final castList = movie.credits?.cast ?? const <Cast>[];
    final crewList = movie.credits?.crew ?? const <Cast>[];
    final backdrops = movie.images?.backdrops ?? const <Backdrop>[];
    final posters = movie.images?.posters ?? const <Backdrop>[];
    final logos = movie.images?.logos ?? const <Backdrop>[];
    final originCountries = movie.originCountry ?? const <String>[];
    final spokenLangs = movie.spokenLanguages ?? const <SpokenLanguage>[];
    final companies = movie.productionCompanies ?? const <ProductionCompany>[];
    final countries = movie.productionCountries ?? const <ProductionCountry>[];
    final releaseGroups = movie.releaseDates?.results ?? const <Result>[];
    final keywords = movie.keywords?.keywords ?? const <Genre>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MovieHeroSection(
          movie: movie,
          displayTitle: displayTitle,
          heroTitleKey: heroTitleKey,
          primaryCert: findPrimaryCertification(releaseGroups),
          onWatchTrailer: onWatchTrailer,
          onGenreTap: onGenreTap,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MovieOverviewSection(
                movie: movie,
                originCountries: originCountries,
                spokenLangs: spokenLangs,
              ),
              if (onAnalyze != null) ...[
                const SizedBox(height: 24),
                MovieAnalysisSection(onAnalyze: onAnalyze!),
              ],
              const SizedBox(height: 24),
              MovieCreditsSection(
                castList: castList,
                crewList: crewList,
                selectedTab: selectedCreditTab,
                onTabChanged: onCreditTabChanged,
                onPersonTap: onPersonTap,
              ),
              const SizedBox(height: 24),
              MovieCollectionSection(
                collection: movie.belongsToCollection,
                onExploreCollection: onExploreCollection,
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
              MovieProductionSection(
                movie: movie,
                companies: companies,
                countries: countries,
              ),
              const SizedBox(height: 24),
              MovieReleaseDatesSection(
                groups: releaseGroups,
                selectedIndex: selectedReleaseCountryIndex,
                onChanged: onReleaseCountryChanged,
              ),
              const SizedBox(height: 24),
              MovieTagsLinksSection(
                keywords: keywords,
                homepage: movie.homepage,
                externalIds: movie.externalIds,
                onOpenExternalUrl: onOpenExternalUrl,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
