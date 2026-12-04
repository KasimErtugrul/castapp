import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../controllers/movie_detail_controller.dart';
import '../../../app/theme/theme_extensions.dart';

class MovieDetailPage extends StatefulWidget {
  const MovieDetailPage({
    super.key,
    this.movieId,
    this.onShare,
    this.onBookmark,
    this.onWatchTrailer,
    this.onExploreCollection,
    this.onOpenExternalUrl,
    this.onPersonTap,
  });

  final int? movieId;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;
  final VoidCallback? onWatchTrailer;
  final void Function(int collectionId, String? collectionName)?
  onExploreCollection;
  final void Function(String url, String label)? onOpenExternalUrl;
  final void Function(int personId, String? personName)? onPersonTap;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  static const String _tmdbImageBase = 'https://image.tmdb.org/t/p';

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroTitleKey = GlobalKey();

  bool _showAppBarTitle = false;
  int _selectedCreditTab = 0; // 0: Oyuncular, 1: Ekip
  int _selectedMediaTab = 0; // 0: Kareler, 1: Afiş, 2: Logo
  int _selectedReleaseCountryIndex = 0;

  MovieDetailController? _controller;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    if (Get.isRegistered<MovieDetailController>()) {
      _controller = Get.find<MovieDetailController>();
      final id = widget.movieId;
      if (id != null && id > 0 && _controller!.movieDetail.value?.id != id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _controller?.fetchMovieDetails(id);
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final titleContext = _heroTitleKey.currentContext;
    if (titleContext == null) return;

    final box = titleContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final topThreshold = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final titleBottomY = box.localToGlobal(Offset.zero).dy + box.size.height;
    final shouldShow = titleBottomY < topThreshold;

    if (shouldShow != _showAppBarTitle && mounted) {
      setState(() => _showAppBarTitle = shouldShow);
    }
  }

  void _handlePersonTap(Cast person) {
    final personId = person.id;
    if (personId == null) return;

    final personName = (person.name?.trim().isNotEmpty == true)
        ? person.name!.trim()
        : person.originalName?.trim();

    if (widget.onPersonTap != null) {
      widget.onPersonTap!(personId, personName);
      return;
    }

    Get.toNamed(
      '${AppRoutes.personDetail}?personId=$personId',
      arguments: {'personId': personId, 'name': personName},
    );
  }

  String? _imageUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.trim().isEmpty) return null;
    final clean = path.startsWith('/') ? path : '/$path';
    return '$_tmdbImageBase/$size$clean';
  }

  String _formatDate(DateTime? date, {String pattern = 'd MMM yyyy'}) {
    if (date == null) return '—';
    return DateFormat(pattern).format(date);
  }

  String _formatRuntime(int? minutes) {
    if (minutes == null || minutes <= 0) return '—';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '$minutes dk';
    if (mins == 0) return '$hours sa';
    return '$hours sa $mins dk';
  }

  String _formatCurrency(int? amount) {
    if (amount == null || amount <= 0) return 'Belirtilmemiş';
    return NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '\$',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatInt(int? value) {
    if (value == null) return '0';
    return NumberFormat('#,##0', 'tr_TR').format(value);
  }

  String _formatDecimal(double? value, {int decimals = 1}) {
    if (value == null) return '0.0';
    return value.toStringAsFixed(decimals);
  }

  String _initials(String? name) {
    final clean = (name ?? '').trim();
    if (clean.isEmpty) return '?';
    final parts = clean
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(1, 2))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final controller =
        _controller ??
        (Get.isRegistered<MovieDetailController>()
            ? Get.find<MovieDetailController>()
            : null);

    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Film Detayı'),
        ),
        body: const Center(child: Text('MovieDetailController bulunamadı.')),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.movieDetail.value == null) {
          return Center(
            child: CircularProgressIndicator(color: context.scheme.primary),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.movieDetail.value == null) {
          return _ErrorView(
            message: controller.errorMessage.value,
            onRetry: widget.movieId != null
                ? () => controller.fetchMovieDetails(widget.movieId!)
                : null,
          );
        }

        final movie = controller.movieDetail.value;
        if (movie == null) {
          return const Center(child: Text('Film detayı bulunamadı.'));
        }

        final displayTitle = (movie.title?.trim().isNotEmpty == true)
            ? movie.title!.trim()
            : ((movie.originalTitle?.trim().isNotEmpty == true)
                  ? movie.originalTitle!.trim()
                  : 'Adsız Yapım');

        return Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 32),
              child: _MovieDetailBody(
                movie: movie,
                displayTitle: displayTitle,
                heroTitleKey: _heroTitleKey,
                selectedCreditTab: _selectedCreditTab,
                selectedMediaTab: _selectedMediaTab,
                selectedReleaseCountryIndex: _selectedReleaseCountryIndex,
                onCreditTabChanged: (idx) =>
                    setState(() => _selectedCreditTab = idx),
                onMediaTabChanged: (idx) =>
                    setState(() => _selectedMediaTab = idx),
                onReleaseCountryChanged: (idx) =>
                    setState(() => _selectedReleaseCountryIndex = idx),
                onShare: widget.onShare,
                onBookmark: widget.onBookmark,
                onWatchTrailer: widget.onWatchTrailer,
                onExploreCollection: widget.onExploreCollection,
                onOpenExternalUrl: widget.onOpenExternalUrl,
                onPersonTap: _handlePersonTap,
                imageUrl: _imageUrl,
                formatDate: _formatDate,
                formatRuntime: _formatRuntime,
                formatCurrency: _formatCurrency,
                formatInt: _formatInt,
                formatDecimal: _formatDecimal,
                initials: _initials,
              ),
            ),
            _buildDynamicAppBar(context, displayTitle),
          ],
        );
      }),
    );
  }

  Widget _buildDynamicAppBar(BuildContext context, String title) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final showSolidBar = _showAppBarTitle;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: showSolidBar
            ? context.scheme.surface.withValues(alpha: 0.97)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: showSolidBar
                ? context.scheme.outlineVariant.withValues(alpha: 0.55)
                : Colors.transparent,
          ),
        ),
        boxShadow: showSolidBar
            ? const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const [],
      ),
      child: SizedBox(
        height: kToolbarHeight - 8,
        child: Row(
          children: [
            _headerIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Geri dön',
              solidBg: showSolidBar,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedOpacity(
                opacity: showSolidBar ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.scheme.onSurface,
                  ),
                ),
              ),
            ),
            if (widget.onBookmark != null) ...[
              const SizedBox(width: 8),
              _headerIconButton(
                icon: Icons.bookmark_border,
                tooltip: 'Kaydet',
                solidBg: showSolidBar,
                onTap: widget.onBookmark!,
              ),
            ],
            if (widget.onShare != null) ...[
              const SizedBox(width: 8),
              _headerIconButton(
                icon: Icons.share,
                tooltip: 'Paylaş',
                solidBg: showSolidBar,
                onTap: widget.onShare!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required bool solidBg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: solidBg
          ? context.scheme.surfaceContainer
          : context.scheme.surfaceContainerLowest.withValues(alpha: 0.90),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: context.scheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _MovieDetailBody extends StatelessWidget {
  const _MovieDetailBody({
    required this.movie,
    required this.displayTitle,
    required this.heroTitleKey,
    required this.selectedCreditTab,
    required this.selectedMediaTab,
    required this.selectedReleaseCountryIndex,
    required this.onCreditTabChanged,
    required this.onMediaTabChanged,
    required this.onReleaseCountryChanged,
    required this.onShare,
    required this.onBookmark,
    required this.onWatchTrailer,
    required this.onExploreCollection,
    required this.onOpenExternalUrl,
    required this.onPersonTap,
    required this.imageUrl,
    required this.formatDate,
    required this.formatRuntime,
    required this.formatCurrency,
    required this.formatInt,
    required this.formatDecimal,
    required this.initials,
  });

  final MovieDetailModel movie;
  final String displayTitle;
  final GlobalKey heroTitleKey;
  final int selectedCreditTab;
  final int selectedMediaTab;
  final int selectedReleaseCountryIndex;
  final ValueChanged<int> onCreditTabChanged;
  final ValueChanged<int> onMediaTabChanged;
  final ValueChanged<int> onReleaseCountryChanged;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;
  final VoidCallback? onWatchTrailer;
  final void Function(int collectionId, String? collectionName)?
  onExploreCollection;
  final void Function(String url, String label)? onOpenExternalUrl;
  final void Function(Cast person) onPersonTap;
  final String? Function(String? path, {String size}) imageUrl;
  final String Function(DateTime? date, {String pattern}) formatDate;
  final String Function(int? minutes) formatRuntime;
  final String Function(int? amount) formatCurrency;
  final String Function(int? value) formatInt;
  final String Function(double? value, {int decimals}) formatDecimal;
  final String Function(String? name) initials;

  // Görsel (backdrop) üstü katmanlar: tema ne olursa olsun koyu zemin +
  // açık yazı kalmalı. Bu yüzden bunlar tema renginden bağımsız sabittir.
  static const Color _imageScrim = Color(0xFF2D3133);
  static const Color _onImage = Color(0xFFEFF1F3);

  @override
  Widget build(BuildContext context) {
    final castList = movie.credits?.cast ?? const <Cast>[];
    final crewList = movie.credits?.crew ?? const <Cast>[];
    final backdrops = movie.images?.backdrops ?? const <Backdrop>[];
    final posters = movie.images?.posters ?? const <Backdrop>[];
    final logos = movie.images?.logos ?? const <Backdrop>[];
    final genres = movie.genres ?? const <Genre>[];
    final originCountries = movie.originCountry ?? const <String>[];
    final spokenLangs = movie.spokenLanguages ?? const <SpokenLanguage>[];
    final collection = movie.belongsToCollection;
    final companies = movie.productionCompanies ?? const <ProductionCompany>[];
    final countries = movie.productionCountries ?? const <ProductionCountry>[];
    final releaseGroups = movie.releaseDates?.results ?? const <Result>[];
    final keywords = movie.keywords?.keywords ?? const <Genre>[];
    final ext = movie.externalIds;

    final primaryCert = _findPrimaryCertification(releaseGroups);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeroSection(context, genres: genres, primaryCert: primaryCert),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildOverviewSection(
                context,
                originCountries: originCountries,
                spokenLangs: spokenLangs,
              ),
              const SizedBox(height: 24),
              _buildCreditsSection(context, castList: castList, crewList: crewList),
              const SizedBox(height: 24),
              _buildCollectionSection(context, collection),
              const SizedBox(height: 24),
              _buildMediaSection(
                context,
                backdrops: backdrops,
                posters: posters,
                logos: logos,
              ),
              const SizedBox(height: 24),
              _buildProductionSection(
                context,
                companies: companies,
                countries: countries,
              ),
              const SizedBox(height: 24),
              _buildReleaseDatesSection(context, releaseGroups),
              const SizedBox(height: 24),
              _buildTagsAndLinksSection(context, keywords: keywords, ext: ext),
            ],
          ),
        ),
      ],
    );
  }

  String? _findPrimaryCertification(List<Result> groups) {
    for (final g in groups) {
      final list = g.releaseDates ?? const <ReleaseDate>[];
      for (final r in list) {
        final c = r.certification?.trim();
        if (c != null && c.isNotEmpty) return c;
      }
    }
    return null;
  }

  Widget _buildHeroSection(
    BuildContext context, {
    required List<Genre> genres,
    required String? primaryCert,
  }) {
    final backdrop = imageUrl(movie.backdropPath, size: 'w780');
    final poster = imageUrl(movie.posterPath, size: 'w342');
    final hasOriginalTitle =
        movie.originalTitle != null &&
        movie.originalTitle!.trim().isNotEmpty &&
        movie.originalTitle!.trim() != displayTitle;
    final hasTagline =
        movie.tagline != null && movie.tagline!.trim().isNotEmpty;
    final hasAdultOrSoftcore =
        (movie.adult ?? false) || (movie.softcore ?? false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 224,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (backdrop != null)
                Image.network(
                  backdrop,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: _imageScrim),
                )
              else
                Container(color: _imageScrim),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      _imageScrim.withValues(alpha: 0.70),
                      Colors.transparent,
                      _imageScrim.withValues(alpha: 0.90),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: Container(
            decoration: BoxDecoration(
              color: context.scheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -40),
                      child: Container(
                        width: 108,
                        height: 162,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: context.scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.expand(
                            child: poster != null
                                ? Image.network(
                                    poster,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _posterFallback(context),
                                  )
                                : _posterFallback(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (movie.status != null &&
                                    movie.status!.trim().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.scheme.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      movie.status!.trim(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: context.scheme.onPrimary,
                                      ),
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.scheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    primaryCert ??
                                        (movie.id != null
                                            ? '#${movie.id}'
                                            : 'Yapım'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: context.scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              key: heroTitleKey,
                              displayTitle,
                              style: TextStyle(
                                fontSize: 26,
                                height: 1.2,
                                letterSpacing: -0.25,
                                fontWeight: FontWeight.w700,
                                color: context.scheme.onSurface,
                              ),
                            ),
                            if (hasOriginalTitle) ...[
                              const SizedBox(height: 2),
                              Text(
                                movie.originalTitle!.trim(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasTagline) ...[
                  Text(
                    '“${movie.tagline!.trim()}”',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: context.scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _metaInline(
                      context,
                      icon: Icons.calendar_today,
                      text: formatDate(movie.releaseDate),
                    ),
                    Text('•', style: TextStyle(color: context.scheme.onSurfaceVariant)),
                    _metaInline(
                      context,
                      icon: Icons.schedule,
                      text: formatRuntime(movie.runtime),
                    ),
                    Text('•', style: TextStyle(color: context.scheme.onSurfaceVariant)),
                    _metaInline(
                      context,
                      icon: Icons.shield,
                      text: hasAdultOrSoftcore
                          ? 'Özel İçerik Etiketli'
                          : 'Yetişkin / Softcore İçerik Yok',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.scheme.outlineVariant.withValues(alpha: 0.40),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, size: 22, color: context.scheme.secondary),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: formatDecimal(
                                    movie.voteAverage,
                                    decimals: 1,
                                  ),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: context.scheme.onSurface,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: ' / 10',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: context.scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${formatInt(movie.voteCount)} oy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 32,
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: context.scheme.outlineVariant.withValues(alpha: 0.50),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatDecimal(movie.popularity, decimals: 1),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: context.scheme.onSurface,
                                ),
                              ),
                              Text(
                                'Popülerlik',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (movie.video == true && onWatchTrailer != null)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: context.scheme.primary,
                            foregroundColor: context.scheme.onPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: onWatchTrailer,
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text(
                            'Fragman',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (genres.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: genres.map((g) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: context.scheme.outlineVariant.withValues(alpha: 0.60),
                          ),
                        ),
                        child: Text(
                          g.name ?? '—',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _posterFallback(BuildContext context) {
    return Container(
      color: context.scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.movie_outlined, color: context.scheme.onSurfaceVariant),
    );
  }

  Widget _metaInline(BuildContext context, {required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.scheme.primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildOverviewSection(BuildContext context, {
    required List<String> originCountries,
    required List<SpokenLanguage> spokenLangs,
  }) {
    final spokenText = spokenLangs.isEmpty
        ? '—'
        : spokenLangs
              .map((l) {
                final eng = l.englishName?.trim();
                final nat = l.name?.trim();
                if (eng != null &&
                    eng.isNotEmpty &&
                    nat != null &&
                    nat.isNotEmpty &&
                    eng != nat) {
                  return '$eng ($nat)';
                }
                return eng ?? nat ?? l.iso6391 ?? '—';
              })
              .join(' • ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Konu',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          (movie.overview?.trim().isNotEmpty == true)
              ? movie.overview!.trim()
              : 'Özet bilgisi bulunmuyor.',
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: context.scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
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
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Orijinal Dil',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (movie.originalLanguage?.trim().isNotEmpty == true)
                              ? movie.originalLanguage!.toUpperCase()
                              : '—',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menşei Ülke',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          originCountries.isEmpty
                              ? '—'
                              : originCountries.join(', '),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                'Konuşulan Diller',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                spokenText,
                style: TextStyle(fontSize: 14, color: context.scheme.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreditsSection(BuildContext context, {
    required List<Cast> castList,
    required List<Cast> crewList,
  }) {
    final isCast = selectedCreditTab == 0;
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
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pillSegment(
                    context,
                    label: 'Oyuncular (${castList.length})',
                    selected: selectedCreditTab == 0,
                    onTap: () => onCreditTabChanged(0),
                  ),
                  _pillSegment(
                    context,
                    label: 'Ekip (${crewList.length})',
                    selected: selectedCreditTab == 1,
                    onTap: () => onCreditTabChanged(1),
                  ),
                ],
              ),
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
                final avatar = imageUrl(person.profilePath, size: 'w185');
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
                                        _personInitialBox(context, name),
                                  )
                                : _personInitialBox(context, name),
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

  Widget _personInitialBox(BuildContext context, String name) {
    return Container(
      color: context.scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text(
        initials(name),
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildCollectionSection(BuildContext context, BelongsToCollection? collection) {
    if (collection == null) return const SizedBox.shrink();

    final colBackdrop = imageUrl(collection.backdropPath, size: 'w780');
    final colPoster = imageUrl(collection.posterPath, size: 'w185');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seri',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: context.scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SizedBox(
                height: 128,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (colBackdrop != null)
                      Image.network(
                        colBackdrop,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: _imageScrim),
                      )
                    else
                      Container(color: _imageScrim),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _imageScrim.withValues(alpha: 0.20),
                            _imageScrim.withValues(alpha: 0.60),
                            _imageScrim.withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (colPoster != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                colPoster,
                                width: 48,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Film Serisi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: _onImage,
                                  ),
                                ),
                                Text(
                                  collection.name ?? 'Seri',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: _onImage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      collection.id != null
                          ? 'Koleksiyon #${collection.id}'
                          : 'Seri koleksiyonu',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    if (onExploreCollection != null && collection.id != null)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: context.scheme.primary,
                          foregroundColor: context.scheme.onPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => onExploreCollection!(
                          collection.id!,
                          collection.name,
                        ),
                        child: const Text(
                          'Seriyi Gör',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaSection(BuildContext context, {
    required List<Backdrop> backdrops,
    required List<Backdrop> posters,
    required List<Backdrop> logos,
  }) {
    final activeItems = selectedMediaTab == 0
        ? backdrops
        : (selectedMediaTab == 1 ? posters : logos);
    final size = selectedMediaTab == 0
        ? 'w780'
        : (selectedMediaTab == 1 ? 'w342' : 'w300');
    final isPoster = selectedMediaTab == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Medya',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pillSegment(
                    context,
                    label: 'Kareler (${backdrops.length})',
                    selected: selectedMediaTab == 0,
                    onTap: () => onMediaTabChanged(0),
                  ),
                  _pillSegment(
                    context,
                    label: 'Afiş (${posters.length})',
                    selected: selectedMediaTab == 1,
                    onTap: () => onMediaTabChanged(1),
                  ),
                  _pillSegment(
                    context,
                    label: 'Logo (${logos.length})',
                    selected: selectedMediaTab == 2,
                    onTap: () => onMediaTabChanged(2),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (activeItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.image_not_supported,
                  size: 22,
                  color: context.scheme.onSurfaceVariant,
                ),
                SizedBox(height: 6),
                Text(
                  'Bu kategori için henüz görsel eklenmemiş.',
                  style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: isPoster ? 236 : 186,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: activeItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final img = activeItems[index];
                final url = imageUrl(img.filePath, size: size);
                final dims = '${img.width ?? '—'}×${img.height ?? '—'}';
                final lang = (img.iso6391 != null && img.iso6391!.isNotEmpty)
                    ? ' • ${img.iso6391!.toUpperCase()}'
                    : '';
                final score =
                    '★ ${formatDecimal(img.voteAverage, decimals: 1)} (${formatInt(img.voteCount)})';

                return Container(
                  width: isPoster ? 136 : 256,
                  decoration: BoxDecoration(
                    color: context.scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.scheme.outlineVariant.withValues(alpha: 0.40),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: url != null
                            ? Image.network(
                                url,
                                fit: isPoster
                                    ? BoxFit.cover
                                    : (selectedMediaTab == 2
                                          ? BoxFit.contain
                                          : BoxFit.cover),
                                errorBuilder: (_, _, _) =>
                                    Container(color: context.scheme.surfaceContainerLow),
                              )
                            : Container(color: context.scheme.surfaceContainerLow),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '$dims$lang',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              score,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: context.scheme.onSurfaceVariant,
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
          ),
      ],
    );
  }

  Widget _buildProductionSection(BuildContext context, {
    required List<ProductionCompany> companies,
    required List<ProductionCountry> countries,
  }) {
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
                      formatCurrency(movie.budget),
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
                      formatCurrency(movie.revenue),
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
                  final logo = imageUrl(comp.logoPath, size: 'w185');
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

  Widget _buildReleaseDatesSection(BuildContext context, List<Result> groups) {
    if (groups.isEmpty) return const SizedBox.shrink();

    final safeIndex = selectedReleaseCountryIndex.clamp(0, groups.length - 1);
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
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(groups.length, (index) {
                final code = groups[index].iso31661 ?? '—';
                return _pillSegment(
                  context,
                  label: code,
                  selected: index == safeIndex,
                  onTap: () => onReleaseCountryChanged(index),
                );
              }),
            ),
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
                            '${formatDate(rd.releaseDate, pattern: 'd MMMM yyyy')}${rd.iso6391 != null ? ' • Dil: ${rd.iso6391!.toUpperCase()}' : ''}${rd.note != null && rd.note!.trim().isNotEmpty ? ' • ${rd.note!.trim()}' : ''}',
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

  Widget _buildTagsAndLinksSection(BuildContext context, {
    required List<Genre> keywords,
    required ExternalIds? ext,
  }) {
    final hasHomepage =
        movie.homepage != null && movie.homepage!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Etiketler ve Bağlantılar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        if (keywords.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: keywords.map((kw) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  kw.name ?? '—',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        if (hasHomepage) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: context.scheme.primary,
                foregroundColor: context.scheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: const StadiumBorder(),
              ),
              onPressed: onOpenExternalUrl == null
                  ? null
                  : () => onOpenExternalUrl!(
                      movie.homepage!.trim(),
                      'Resmi Web Sitesi',
                    ),
              icon: const Icon(Icons.language, size: 18),
              label: const Text(
                'Resmi Web Sitesini Ziyaret Et',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
        if (ext != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _externalCard(
                  context,
                  title: 'IMDb',
                  value: ext.imdbId,
                  url: ext.imdbId != null && ext.imdbId!.trim().isNotEmpty
                      ? 'https://www.imdb.com/title/${ext.imdbId!.trim()}'
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _externalCard(
                  context,
                  title: 'Wikidata',
                  value: ext.wikidataId,
                  url:
                      ext.wikidataId != null &&
                          ext.wikidataId!.trim().isNotEmpty
                      ? 'https://www.wikidata.org/wiki/${ext.wikidataId!.trim()}'
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _socialCard(context, label: 'Facebook', value: ext.facebookId),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _socialCard(context, label: 'Instagram', value: ext.instagramId),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _socialCard(context, label: 'X / Twitter', value: ext.twitterId),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _externalCard(BuildContext context, {
    required String title,
    required String? value,
    required String? url,
  }) {
    final hasVal = value != null && value.trim().isNotEmpty;
    final canOpen = hasVal && url != null && onOpenExternalUrl != null;

    return Material(
      color: context.scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canOpen ? () => onOpenExternalUrl!(url, title) : null,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasVal ? value.trim() : '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (canOpen)
                Icon(Icons.open_in_new, size: 18, color: context.scheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialCard(BuildContext context, {required String label, required String? value}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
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
          const SizedBox(height: 2),
          Text(
            (value != null && value.trim().isNotEmpty) ? value.trim() : '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.scheme.onSurface),
          ),
        ],
      ),
    );
  }

  Widget _pillSegment(BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? context.scheme.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? context.scheme.primary : context.scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: context.scheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.scheme.primary,
                ),
                onPressed: onRetry,
                child: const Text('Tekrar Dene'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
