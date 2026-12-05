// lib/presentations/ui/person_detail/widgets/credit_card.dart
// Yapımlar sekmesindeki tek yapım kartı (film/dizi ayrımı, özet aç/kapa).
// FİLM kartına basınca film detayı, DİZİ kartına basınca dizi detayı
// sayfası açılır (oyuncu ya da ekip fark etmez).
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../../common/tag_pill.dart';
import '../../common/tmdb_image.dart';
import '../person_detail_utils.dart';

class PersonCreditCard extends StatefulWidget {
  const PersonCreditCard({super.key, required this.entry, this.birthday});
  final CreditEntry entry;
  final DateTime? birthday;

  @override
  State<PersonCreditCard> createState() => _PersonCreditCardState();
}

class _PersonCreditCardState extends State<PersonCreditCard> {
  bool _showOverview = false;

  /// Kartın başlık, afiş ve tıklama hedefi için kullandığı birincil
  /// kayıt; aynı yapıma ait tüm roller tek kartta gösterilir.
  Cast get _c => widget.entry.primary;

  bool get _isTv {
    final mt = _c.mediaType?.trim().toLowerCase();
    if (mt == 'tv') return true;
    if (mt == 'movie') return false;
    return (_c.name != null && _c.name!.trim().isNotEmpty) &&
        (_c.title == null || _c.title!.trim().isEmpty);
  }

  /// Kart tıklanabilir mi? Film VE dizi yapımı için geçerli; sadece
  /// geçerli bir TMDB id'si varsa detay sayfasına gidilebilir.
  bool get _canOpenDetail {
    final id = _c.id;
    return id != null && id > 0;
  }

  /// Kartına basıldığında ilgili detay sayfasına gider:
  /// dizi ise dizi detayı, değilse film detayı.
  void _openDetail() {
    final id = _c.id;
    /* log(
      'PersonCreditCard: openDetail: id=$id, title=${_c.title}, name=${_c.name}',
    ); */
    if (id == null || id <= 0) return;

    if (_isTv) {
      Get.toNamed(
        '${AppRoutes.tvSeriesDetail}?seriesId=$id',
        arguments: <String, Object?>{
          'seriesId': id,
          'mediaType': 'tv',
          'title': _displayTitle,
        },
      );
      return;
    }

    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=$id',
      arguments: <String, Object?>{
        'movieId': id,
        'mediaType': 'movie',
        'title': _displayTitle,
      },
    );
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

  /// Ekip görevleri: aynı yapımdaki tüm görevler tek satırda,
  /// tekrarlar ayıklanarak "Yönetmen - Senarist" biçiminde birleştirilir.
  String? get _crewRolesText {
    final roles = <String>[];
    for (final item in widget.entry.crewEntries) {
      final job = translateCrewJob(item.job);
      if (job.isNotEmpty && !roles.contains(job)) roles.add(job);
    }
    if (roles.isNotEmpty) return roles.join(' - ');

    // Görev alanı boş olan kayıtlar için departman etiketine düş.
    final departments = <String>[];
    for (final item in widget.entry.crewEntries) {
      final dept = item.department?.trim();
      if (dept == null || dept.isEmpty) continue;
      final label = departmentLabels[dept] ?? dept;
      if (!departments.contains(label)) departments.add(label);
    }
    return departments.isNotEmpty ? departments.join(' - ') : null;
  }

  /// Oyunculuk rolleri: aynı yapımdaki tüm karakterler tek satırda
  /// "Karakter: X / Y" biçiminde birleştirilir.
  String? get _castRolesText {
    final characters = <String>[];
    for (final item in widget.entry.castEntries) {
      final charName = item.character?.trim();
      if (charName != null && charName.isNotEmpty && !characters.contains(charName)) {
        characters.add(charName);
      }
    }
    if (characters.isEmpty) {
      // Karakter yazılmamış ama oyunculuk kaydı varsa sadece "Oyuncu".
      return widget.entry.hasCast ? 'Oyuncu' : null;
    }
    return 'Karakter: ${characters.join(' / ')}';
  }

  /// Kartta gösterilecek rol satırları: önce ekip görevleri
  /// ("Yönetmen - Senarist"), altında karakter bilgisi.
  List<String> get _roleLines {
    final lines = <String>[];
    final crewLine = _crewRolesText;
    if (crewLine != null) lines.add(crewLine);
    final castLine = _castRolesText;
    if (castLine != null && !lines.contains(castLine)) lines.add(castLine);
    return lines;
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
      child: InkWell(
        // Film kartına basınca film detayına, dizi kartına basınca dizi
        // detayına gider; id'si bilinmeyen kartlar tıklanamaz.
        onTap: _canOpenDetail ? _openDetail : null,
        borderRadius: BorderRadius.circular(14),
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
                      child: TmdbImage(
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
                            if (widget.entry.hasCast) ...[
                              TagPill(
                                label: 'OYUNCU',
                                bgColor: context.appColors.infoBg,
                                fgColor: context.appColors.infoFg,
                              ),
                            ],
                            if (widget.entry.hasCrew) ...[
                              if (widget.entry.hasCast) const SizedBox(width: 6),
                              TagPill(
                                label: 'EKİP',
                                bgColor: context.appColors.accentBg,
                                fgColor: context.appColors.accentFg,
                              ),
                            ],
                            if (_mediaTypeLabel != null) ...[
                              const SizedBox(width: 6),
                              TagPill(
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _displayTitle,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            // Detay sayfası açılabilen kartlarda
                            // tıklanabilirlik ipucu: sağda küçük
                            // yönlendirme oku.
                            if (_canOpenDetail)
                              Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: context.scheme.onSurfaceVariant,
                              ),
                          ],
                        ),
                        if (_roleLines.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          // Roller: ekip görevleri tek satır
                          // ("Yönetmen - Senarist"), karakter altında.
                          for (final line in _roleLines) ...[
                            Text(
                              line,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: context.scheme.onSurface,
                              ),
                            ),
                            if (line != _roleLines.last)
                              const SizedBox(height: 2),
                          ],
                        ],
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (_ageAtProduction != null)
                              TagPill(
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
      ),
    );
  }
}
