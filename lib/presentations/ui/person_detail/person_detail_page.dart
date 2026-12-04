import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../../data/models/person_detail_model.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../controllers/person_detail_controller.dart';
import 'person_detail_utils.dart';

const String _tmdbImageBase = 'https://image.tmdb.org/t/p';

class PersonDetailPage extends StatefulWidget {
  const PersonDetailPage({super.key, required this.personId});

  final int personId;

  @override
  State<PersonDetailPage> createState() => _PersonDetailPageState();
}

class _PersonDetailPageState extends State<PersonDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PersonDetailController _controller;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _controller = Get.find<PersonDetailController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.ensureLoaded(widget.personId);
    });
  }

  @override
  void didUpdateWidget(covariant PersonDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.personId != widget.personId) {
      _tabController.animateTo(0);
      _controller.fetchPersonDetails(widget.personId);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (_controller.isLoading.value &&
            _controller.personDetail.value == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Kişi Detayı')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final detail = _controller.personDetail.value;
        if (detail == null) {
          final msg = _controller.errorMessage.value.isNotEmpty
              ? _controller.errorMessage.value
              : 'Kişi bilgisi bulunamadı.';
          return Scaffold(
            appBar: AppBar(title: const Text('Kişi Detayı')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 48,
                      color: context.scheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      msg,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.scheme.onSurfaceVariant),
                    ),
                    if (widget.personId > 0) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () =>
                            _controller.fetchPersonDetails(widget.personId),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        return _PersonDetailContent(
          detail: detail,
          tabController: _tabController,
          isRefreshing: _controller.isLoading.value,
          onRefresh: () =>
              _controller.fetchPersonDetails(detail.id ?? widget.personId),
        );
      }),
    );
  }
}

class _PersonDetailContent extends StatelessWidget {
  const _PersonDetailContent({
    required this.detail,
    required this.tabController,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final PersonDetailModel detail;
  final TabController tabController;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;

  String get _displayName {
    final trimmed = detail.name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return 'İsimsiz Kişi';
  }

  String? get _departmentText {
    final dept = detail.knownForDepartment?.trim();
    if (dept == null || dept.isEmpty) return null;
    return departmentLabels[dept] ?? dept;
  }

  @override
  Widget build(BuildContext context) {
    final castCount = detail.combinedCredits?.cast?.length ?? 0;
    final crewCount = detail.combinedCredits?.crew?.length ?? 0;
    final mediaCount = detail.images?.profiles?.length ?? 0;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          // 1. EN ÜSTTE STANDART APP BAR
          SliverAppBar(
            pinned: true,
            floating: false,
            elevation: 0,
            backgroundColor: context.scheme.surfaceContainerLowest,
            foregroundColor: context.scheme.onSurface,
            title: Text(
              _displayName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            actions: [
              if (isRefreshing)
                const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
          // 2. APP BAR'IN ALTINDA PROFİL BİLGİLERİ
          SliverToBoxAdapter(
            child: _ProfileHeader(
              detail: detail,
              displayName: _displayName,
              departmentText: _departmentText,
              castCount: castCount,
              crewCount: crewCount,
              mediaCount: mediaCount,
            ),
          ),
          // 3. PROFİLİN ALTINDA TABBAR (Yukarı kaydırınca AppBar'ın altına yapışır)
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: tabController,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: context.scheme.onSurfaceVariant,
                indicatorWeight: 2.5,
                tabs: [
                  const Tab(text: 'Hakkında'),
                  Tab(text: 'Yapımlar (${castCount + crewCount})'),
                  Tab(text: 'Medya ($mediaCount)'),
                ],
              ),
              context.scheme.surfaceContainerLowest,
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: tabController,
        children: [
          _AboutTab(detail: detail, onRefresh: onRefresh),
          _CreditsTab(
            combinedCredits: detail.combinedCredits,
            birthday: detail.birthday,
            onRefresh: onRefresh,
          ),
          _MediaTab(
            images: detail.images,
            personName: _displayName,
            onRefresh: onRefresh,
          ),
        ],
      ),
    );
  }
}

// TabBar'ın en üste yapışmasını sağlayan delegate
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar, this.backgroundColor);
  final TabBar tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar ||
      backgroundColor != oldDelegate.backgroundColor;
}

// ============================================================================
// PROFİL BAŞLIĞI (AppBar'ın hemen altında durur)
// ============================================================================
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.detail,
    required this.displayName,
    required this.departmentText,
    required this.castCount,
    required this.crewCount,
    required this.mediaCount,
  });

  final PersonDetailModel detail;
  final String displayName;
  final String? departmentText;
  final int castCount;
  final int crewCount;
  final int mediaCount;

  @override
  Widget build(BuildContext context) {
    final ageSummary = calculateAgeSummary(detail.birthday, detail.deathday);

    return Container(
      padding: const EdgeInsets.all(16),
      color: context.scheme.surfaceContainerLowest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _AvatarBox(
                profilePath: detail.profilePath,
                fallbackText: displayName,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (departmentText != null)
                          _TagPill(
                            label: departmentText!,
                            bgColor: context.appColors.infoBg,
                            fgColor: context.appColors.infoFg,
                          ),
                        if (detail.popularity != null)
                          _TagPill(
                            label:
                                'Popülerlik: ${detail.popularity!.toStringAsFixed(1)}',
                            bgColor: context.appColors.warningBg,
                            fgColor: context.appColors.warningFg,
                          ),
                        if (detail.adult == true)
                          _TagPill(
                            label: '18+ / Yetişkin',
                            bgColor: context.appColors.dangerBg,
                            fgColor: context.appColors.dangerFg,
                          ),
                      ],
                    ),
                    if (ageSummary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        ageSummary,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Oyuncu',
                  value: '$castCount',
                  icon: Icons.theater_comedy_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Ekip',
                  value: '$crewCount',
                  icon: Icons.movie_creation_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Fotoğraf',
                  value: '$mediaCount',
                  icon: Icons.photo_library_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DİĞER SEKMELER VE YARDIMCI WIDGET'LAR (Değişmedi)
// ============================================================================
class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.detail, required this.onRefresh});
  final PersonDetailModel detail;
  final Future<void> Function() onRefresh;

  List<_ExternalEntry> _buildExternalEntries(ExternalIds? ext) {
    if (ext == null) return const [];
    final entries = <_ExternalEntry>[];
    void addIfPresent(String label, String? rawValue, IconData icon) {
      final value = rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        entries.add(_ExternalEntry(label: label, value: value, icon: icon));
      }
    }

    addIfPresent('IMDb', ext.imdbId, Icons.movie_filter_outlined);
    addIfPresent('Instagram', ext.instagramId, Icons.camera_alt_outlined);
    addIfPresent('TikTok', ext.tiktokId, Icons.music_note_outlined);
    addIfPresent('X / Twitter', ext.twitterId, Icons.alternate_email);
    addIfPresent('YouTube', ext.youtubeId, Icons.play_circle_outline);
    addIfPresent('Facebook', ext.facebookId, Icons.public);
    addIfPresent('Wikidata', ext.wikidataId, Icons.account_tree_outlined);
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final aliases = (detail.alsoKnownAs ?? [])
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final bio = detail.biography?.trim();
    final deathText = detail.deathday?.trim();
    final hasDeathday = deathText != null && deathText.isNotEmpty;
    final parsedDeath = hasDeathday ? DateTime.tryParse(deathText) : null;
    final place = detail.placeOfBirth?.trim();
    final hasPlace = place != null && place.isNotEmpty;
    final externalEntries = _buildExternalEntries(detail.externalIds);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  title: 'Biyografi',
                  icon: Icons.article_outlined,
                ),
                const SizedBox(height: 10),
                Text(
                  (bio != null && bio.isNotEmpty)
                      ? bio
                      : 'Bu kişi için biyografi bilgisi bulunmuyor.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: (bio != null && bio.isNotEmpty)
                        ? context.scheme.onSurface
                        : context.scheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  title: 'Kişisel Bilgiler',
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 10),
                _InfoRow(label: 'Cinsiyet', value: genderText(detail.gender)),
                if (detail.birthday != null)
                  _InfoRow(
                    label: 'Doğum Tarihi',
                    value: formatDate(detail.birthday),
                  ),
                if (hasDeathday)
                  _InfoRow(
                    label: 'Vefat Tarihi',
                    value: parsedDeath != null
                        ? formatDate(parsedDeath)
                        : deathText,
                  ),
                if (hasPlace) _InfoRow(label: 'Doğum Yeri', value: place),
              ],
            ),
          ),
          if (externalEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    title: 'Dış Bağlantılar',
                    icon: Icons.share_outlined,
                  ),
                  const SizedBox(height: 10),
                  for (final item in externalEntries)
                    _ExternalLinkTile(entry: item, onCopy: () {}),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreditsTab extends StatefulWidget {
  const _CreditsTab({
    required this.combinedCredits,
    this.birthday,
    required this.onRefresh,
  });
  final CombinedCredits? combinedCredits;
  final DateTime? birthday;
  final Future<void> Function() onRefresh;

  @override
  State<_CreditsTab> createState() => _CreditsTabState();
}

class _CreditsTabState extends State<_CreditsTab> {
  int _filterIndex = 0;
  CreditSortOption _sortOption = CreditSortOption.newest;

  List<Cast> get _castList => widget.combinedCredits?.cast ?? const <Cast>[];
  List<Cast> get _crewList => widget.combinedCredits?.crew ?? const <Cast>[];

  @override
  Widget build(BuildContext context) {
    final entries = processAndSortCredits(
      castList: _castList,
      crewList: _crewList,
      filterIndex: _filterIndex,
      sortOption: _sortOption,
    );

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'Tümü (${_castList.length + _crewList.length})',
                        selected: _filterIndex == 0,
                        onTap: () => setState(() => _filterIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Oyuncu (${_castList.length})',
                        selected: _filterIndex == 1,
                        onTap: () => setState(() => _filterIndex = 1),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Ekip (${_crewList.length})',
                        selected: _filterIndex == 2,
                        onTap: () => setState(() => _filterIndex = 2),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<CreditSortOption>(
                icon: Icon(
                  Icons.sort_rounded,
                  color: context.scheme.onSurfaceVariant,
                ),
                initialValue: _sortOption,
                onSelected: (val) => setState(() => _sortOption = val),
                itemBuilder: (context) => CreditSortOption.values
                    .map(
                      (e) => PopupMenuItem(
                        value: e,
                        child: Text(
                          e.label,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(
                  'Bu kategoride yapım bulunamadı.',
                  style: TextStyle(color: context.scheme.outline),
                ),
              ),
            )
          else
            for (final entry in entries)
              _CreditCard(entry: entry, birthday: widget.birthday),
        ],
      ),
    );
  }
}

class _CreditCard extends StatefulWidget {
  const _CreditCard({required this.entry, this.birthday});
  final CreditEntry entry;
  final DateTime? birthday;

  @override
  State<_CreditCard> createState() => _CreditCardState();
}

class _CreditCardState extends State<_CreditCard> {
  bool _showOverview = false;
  Cast get _c => widget.entry.cast;

  bool get _isTv {
    final mt = _c.mediaType?.trim().toLowerCase();
    if (mt == 'tv') return true;
    if (mt == 'movie') return false;
    return (_c.name != null && _c.name!.trim().isNotEmpty) &&
        (_c.title == null || _c.title!.trim().isEmpty);
  }

  String? get _mediaTypeLabel {
    final mt = _c.mediaType?.trim().toLowerCase();
    if (mt == 'movie') return 'FİLM';
    if (mt == 'tv') return 'DİZİ';
    if (_isTv) return 'DİZİ';
    if (_c.title != null && _c.title!.trim().isNotEmpty) return 'FİLM';
    return mt?.toUpperCase();
  }

  Color get _cardBackgroundColor =>
      _isTv ? context.appColors.seriesSurface : context.appColors.movieSurface;
  Color get _cardBorderColor =>
      _isTv ? context.appColors.seriesBorder : context.appColors.movieBorder;

  String get _displayTitle {
    final t = _c.title?.trim();
    if (t != null && t.isNotEmpty) return t;
    final n = _c.name?.trim();
    if (n != null && n.isNotEmpty) return n;
    return 'Başlıksız Yapım';
  }

  String? get _yearText {
    final rawDate = (_c.releaseDate ?? _c.firstAirDate)?.trim();
    if (rawDate == null || rawDate.length < 4) {
      return _c.firstCreditAirDate?.year.toString();
    }
    return rawDate.substring(0, 4);
  }

  String? get _roleText {
    if (widget.entry.isCrew) {
      final job = _c.job?.trim();
      final dept = _c.department?.trim();
      final mappedDept = dept != null && dept.isNotEmpty
          ? (departmentLabels[dept] ?? dept)
          : null;
      if (job != null && job.isNotEmpty && mappedDept != null) {
        return '$job • $mappedDept';
      }
      return job?.isNotEmpty == true ? job : mappedDept;
    } else {
      final charName = _c.character?.trim();
      if (charName != null && charName.isNotEmpty) return 'Karakter: $charName';
      return null;
    }
  }

  String? get _ageAtProduction {
    final rawDate = _c.releaseDate ?? _c.firstAirDate;
    if (rawDate != null && rawDate.trim().isNotEmpty) {
      return calculateAgeAtCredit(widget.birthday, rawDate);
    }
    if (_c.firstCreditAirDate != null) {
      return calculateAgeAtCredit(
        widget.birthday,
        _c.firstCreditAirDate!.toIso8601String().substring(0, 10),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final poster = _c.posterPath ?? _c.backdropPath;
    final overview = _c.overview?.trim();
    final hasOverview = overview != null && overview.isNotEmpty;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: _cardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _cardBorderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 66,
                    height: 98,
                    child: _TmdbNetworkImage(
                      path: poster,
                      size: 'w185',
                      icon: Icons.movie_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _TagPill(
                            label: widget.entry.isCrew ? 'EKİP' : 'OYUNCU',
                            bgColor: widget.entry.isCrew
                                ? context.appColors.accentBg
                                : context.appColors.infoBg,
                            fgColor: widget.entry.isCrew
                                ? context.appColors.accentFg
                                : context.appColors.infoFg,
                          ),
                          if (_mediaTypeLabel != null) ...[
                            const SizedBox(width: 6),
                            _TagPill(
                              label: _mediaTypeLabel!,
                              bgColor: _isTv
                                  ? context.appColors.seriesBadgeBg
                                  : context.appColors.movieBadgeBg,
                              fgColor: _isTv
                                  ? context.appColors.seriesBadgeFg
                                  : context.appColors.movieBadgeFg,
                            ),
                          ],
                          if (_yearText != null) ...[
                            const Spacer(),
                            Text(
                              _yearText!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: context.scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _displayTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_roleText != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _roleText!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: context.scheme.onSurface,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (_ageAtProduction != null)
                            _TagPill(
                              label: _ageAtProduction!,
                              bgColor: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              fgColor: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          if ((_c.voteAverage ?? 0) > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: context.appColors.star,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  _c.voteAverage!.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasOverview) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _showOverview = !_showOverview),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      overview,
                      maxLines: _showOverview ? null : 2,
                      overflow: _showOverview
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _showOverview ? 'Özeti gizle' : 'Özeti oku',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MediaTab extends StatelessWidget {
  const _MediaTab({
    required this.images,
    required this.personName,
    required this.onRefresh,
  });
  final Images? images;
  final String personName;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final profiles = (images?.profiles ?? const <Profile>[])
        .where((p) => p.filePath != null && p.filePath!.trim().isNotEmpty)
        .toList();

    if (profiles.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 160),
            Center(
              child: Text(
                'Bu kişiye ait görsel bulunamadı.',
                style: TextStyle(color: context.scheme.outline),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2 / 3,
        ),
        itemCount: profiles.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {},
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: _TmdbNetworkImage(
                path: profiles[index].filePath,
                size: 'w342',
                icon: Icons.person_outline,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarBox extends StatelessWidget {
  const _AvatarBox({required this.profilePath, required this.fallbackText});
  final String? profilePath;
  final String fallbackText;
  @override
  Widget build(BuildContext context) {
    final trimmed = profilePath?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return CircleAvatar(
        radius: 43,
        backgroundColor: context.scheme.surfaceContainerHigh,
        child: Text(
          fallbackText.characters.first.toUpperCase(),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: context.scheme.primary.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: SizedBox(
          width: 86,
          height: 86,
          child: _TmdbNetworkImage(
            path: trimmed,
            size: 'w342',
            icon: Icons.person,
          ),
        ),
      ),
    );
  }
}

class _TmdbNetworkImage extends StatelessWidget {
  const _TmdbNetworkImage({
    required this.path,
    required this.size,
    required this.icon,
    this.fit = BoxFit.cover,
  });
  final String? path;
  final String size;
  final IconData icon;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(icon, color: context.scheme.outline),
    );
    final raw = path?.trim();
    if (raw == null || raw.isEmpty) return placeholder;
    final formattedPath = raw.startsWith('/') ? raw : '/$raw';
    return Image.network(
      '$_tmdbImageBase/$size$formattedPath',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });
  final String label;
  final Color bgColor;
  final Color fgColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: primary.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: selected ? primary : context.scheme.onSurfaceVariant,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _ExternalEntry {
  const _ExternalEntry({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
}

class _ExternalLinkTile extends StatelessWidget {
  const _ExternalLinkTile({required this.entry, required this.onCopy});
  final _ExternalEntry entry;
  final VoidCallback onCopy;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              entry.icon,
              size: 18,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
