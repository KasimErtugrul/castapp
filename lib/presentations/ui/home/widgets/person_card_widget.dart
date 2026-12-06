// lib/presentations/ui/home/widgets/person_card_widget.dart
// Instagram tarzı kişi kartı: üst bilgi + büyük poster + küçük poster seçiciler
// + seçili yapımın tüm bilgileri.
// Seçili yapıma basınca: film ise film detayı, dizi ise dizi detayı açılır.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/settings/settings_service.dart';
import '../../../../data/models/person_list_model.dart';
import '../../common/tmdb_image.dart';
import 'info_chip.dart';
import 'person_card_helpers.dart';

class PersonInstagramCard extends StatefulWidget {
  const PersonInstagramCard({
    super.key,
    required this.person,
    this.onTap,
    this.onMovieTap,
    this.onPersonTap,
  });

  final PersonListModel person;
  final VoidCallback? onTap;
  final void Function(KnownForTitle title)? onMovieTap;
  final void Function(PersonListModel person)? onPersonTap;

  @override
  State<PersonInstagramCard> createState() => _PersonInstagramCardState();
}

class _PersonInstagramCardState extends State<PersonInstagramCard> {
  int _selected = 0;
  bool _expanded = false;

  List<KnownForTitle> get _titles => widget.person.knownFor;

  KnownForTitle? get _current {
    if (_titles.isEmpty) return null;
    final i = _selected < _titles.length ? _selected : _titles.length - 1;
    return _titles[i];
  }

  @override
  void didUpdateWidget(covariant PersonInstagramCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Liste yenilenip aynı konuma başka kişi gelirse seçimi sıfırla.
    if (oldWidget.person.personId != widget.person.personId) {
      _selected = 0;
      _expanded = false;
    }
  }

  bool _isMovie(KnownForTitle title) {
    final media = title.mediaType.trim().toLowerCase();
    final content = title.contentType?.trim().toLowerCase();

    if (media == 'tv' || content == 'tv' || content == 'series') {
      return false;
    }
    if (media == 'movie' || content == 'movie') {
      return true;
    }
    return false;
  }

  bool _isTv(KnownForTitle title) {
    final media = title.mediaType.trim().toLowerCase();
    final content = title.contentType?.trim().toLowerCase();
    return media == 'tv' ||
        content == 'tv' ||
        content == 'series' ||
        content == 'dizi';
  }

  /// Poster/bilgi alanına basılınca detay sayfası açılabiliyor mu?
  /// Hem film hem dizi için geçerli; sadece id'si bilinen yapımlar açılır.
  bool _canOpenDetail(KnownForTitle title) {
    return title.id > 0 && (_isMovie(title) || _isTv(title));
  }

  void _openPersonDetail() {
    if (widget.onPersonTap != null) {
      widget.onPersonTap!(widget.person);
      return;
    }
    Get.toNamed(
      '${AppRoutes.personDetail}?personId=${widget.person.personId}',
      arguments: {'personId': widget.person.personId},
    );
  }

  void _openTitleDetail(KnownForTitle title) {
    if (!_canOpenDetail(title)) {
      // Neden geçiş yapılamadığını debug konsolunda görünür kılar.
      if (kDebugMode) {
        debugPrint(
          'PersonCard: detay açılamadı → id=${title.id}, '
          'mediaType=${title.mediaType}, contentType=${title.contentType}',
        );
      }
      return;
    }

    // Dizi ise dizi detay sayfasına git.
    if (_isTv(title)) {
      Get.toNamed(
        '${AppRoutes.tvSeriesDetail}?seriesId=${title.id}',
        arguments: {
          'seriesId': title.id,
          'mediaType': title.mediaType,
          'title': title.title,
        },
      );
      return;
    }

    if (widget.onMovieTap != null) {
      widget.onMovieTap!(title);
      return;
    }
    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=${title.id}',
      arguments: {
        'movieId': title.id,
        'mediaType': title.mediaType,
        'title': title.title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            _buildPoster(current),
            if (current != null) _buildTitleDetails(context, current),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Üst bölüm: kişi bilgileri
  // ------------------------------------------------------------------
  Widget _buildHeader(BuildContext context) {
    final p = widget.person;
    final dept = p.knownForDepartment == null
        ? null
        : (departmentTr[p.knownForDepartment] ?? p.knownForDepartment);
    final gender = genderLabel(p.gender);

    final subtitleParts = <String>[
      ?dept,
      if (gender.isNotEmpty) gender,
      if (p.popularity != null)
        'Popülerlik: ${p.popularity!.toStringAsFixed(1)}',
    ];

    final showOriginalName =
        p.originalName != null &&
        p.originalName!.trim().isNotEmpty &&
        p.originalName != p.personName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openPersonDetail,
            child: ClipOval(
              child: SizedBox(
                width: 44,
                height: 44,
                child: TmdbImage(
                  path: p.profilePath,
                  size: 'w185',
                  icon: Icons.person,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.personName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (showOriginalName)
                  Text(
                    'Orijinal ad: ${p.originalName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                  ),
                if (subtitleParts.isNotEmpty)
                  Text(
                    subtitleParts.join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Büyük poster (seçili yapım) + altta hafif siyah gradyan ve sol altta küçükler
  // ------------------------------------------------------------------
  Widget _buildPoster(KnownForTitle? current) {
    final path = current == null
        ? widget.person.posterPath
        : (current.posterPath ?? current.backdropPath);
    final canOpenDetail = current != null && _canOpenDetail(current);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canOpenDetail ? () => _openTitleDetail(current) : null,
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: appMotion(200),
              child: SizedBox.expand(
                key: ValueKey('poster-${current?.id}-${current?.mediaType}'),
                child: TmdbImage(
                  path: path,
                  size: 'w780',
                  icon: Icons.movie_outlined,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (_titles.length > 1) ...[
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 135,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.60),
                          Colors.black.withValues(alpha: 0.92),
                        ],
                        stops: const [0.0, 0.50, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                bottom: 12,
                child: _buildOverlayThumbnails(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Posterin sol altında yer alan küçük yapım posterleri
  // ------------------------------------------------------------------
  Widget _buildOverlayThumbnails() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _titles.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i < _titles.length - 1 ? 8 : 10),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() {
                  _selected = i;
                  _expanded = false;
                }),
                child: Container(
                  width: 48,
                  height: 68,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      width: 2.2,
                      color: i == _selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TmdbImage(
                      path: _titles[i].posterPath ?? _titles[i].backdropPath,
                      size: 'w185',
                      icon: Icons.movie_outlined,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          Text(
            '${_selected + 1}/${_titles.length}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Seçili yapımın tüm bilgileri
  // ------------------------------------------------------------------
  Widget _buildTitleDetails(BuildContext context, KnownForTitle t) {
    final year = t.releaseDate?.year;
    final hasVotes = (t.voteCount ?? 0) > 0 || (t.voteAverage ?? 0) > 0;
    final showOriginalTitle =
        t.originalTitle != null &&
        t.originalTitle!.trim().isNotEmpty &&
        t.originalTitle != t.title;

    final meta = <String>[
      if (year != null) '$year',
      if (t.popularity != null)
        'Popülerlik: ${t.popularity!.toStringAsFixed(1)}',
    ];

    final overview = t.overview;
    final overviewIsLong = overview != null && overview.length > 140;
    final canOpenDetail = _canOpenDetail(t);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canOpenDetail ? () => _openTitleDetail(t) : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            if (showOriginalTitle)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Orijinal ad: ${t.originalTitle}',
                  style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasVotes)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: context.appColors.star,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        (t.voteAverage ?? 0).toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if ((t.voteCount ?? 0) > 0)
                        Text(
                          ' (${t.voteCount} oy)',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                if (meta.isNotEmpty)
                  Text(
                    meta.join(' • '),
                    style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (t.contentType != null)
                  InfoChip(t.contentType!.toUpperCase(), tone: InfoChipTone.blue),
                if (t.origin != null)
                  InfoChip(t.origin!.toUpperCase(), tone: InfoChipTone.grey),
                if (t.originalLanguage != null)
                  InfoChip(
                    languageName(t.originalLanguage!),
                    tone: InfoChipTone.grey,
                  ),
                for (final c in t.originCountry)
                  InfoChip(c, tone: InfoChipTone.grey),
                for (final g in t.genres) InfoChip(g, tone: InfoChipTone.green),
                if (t.video == true)
                  const InfoChip('VİDEO', tone: InfoChipTone.grey),
              ],
            ),
            if (overview != null) ...[
              const SizedBox(height: 12),
              Text(
                overview,
                maxLines: _expanded ? null : 3,
                overflow: _expanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, height: 1.35),
              ),
              if (t.overviewLang != null && t.overviewLang != 'tr')
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '(${languageName(t.overviewLang!)} özet — Türkçe çeviri yok)',
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            if (overviewIsLong)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(_expanded ? 'Daha az göster' : 'Devamını göster'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
