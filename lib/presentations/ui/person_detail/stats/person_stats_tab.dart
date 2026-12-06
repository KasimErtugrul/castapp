// lib/presentations/ui/person_detail/stats/person_stats_tab.dart
// "İstatistikler" sekmesi: combined credits üzerinde kapsamlı ama
// sindirilebilir analiz. Grafikler fl_chart; dağılımlar özel barlar.
// Hesaplama mantığı person_stats_analyzer.dart'tadır.
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../../common/tag_pill.dart';
import '../../common/tmdb_image.dart';
import 'person_stats_analyzer.dart';

class PersonStatsTab extends StatelessWidget {
  const PersonStatsTab({super.key, required this.combinedCredits});

  final CombinedCredits? combinedCredits;

  @override
  Widget build(BuildContext context) {
    final stats = analyzePersonStats(combinedCredits);

    if (!stats.hasData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.insights_outlined,
                  size: 48, color: context.scheme.outline),
              const SizedBox(height: 12),
              Text(
                'İstatistik için yeterli yapım bilgisi yok.',
                style: TextStyle(color: context.scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    final cs = Theme.of(context).colorScheme;
    final primary = cs.primary;
    final secondary = cs.secondary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // ---- Kariyer başlangıcı banner ----
        if (stats.careerStartYear != null)
          _InfoBanner(
            icon: Icons.flag_outlined,
            text: 'İlk kayda geçen yapıt: ${stats.careerStartYear}'
                '${stats.careerStartTitle != null ? ' • ${stats.careerStartTitle}' : ''}',
          ),
        const SizedBox(height: 12),

        // ---- 1. Özet kartları ----
        _SectionCard(
          title: 'Genel Bakış',
          child: _SummaryGrid(stats: stats),
        ),
        const SizedBox(height: 14),

        // ---- 2. Kariyer ritmi (bar chart) ----
        if (stats.activityBuckets.length >= 2)
          _SectionCard(
            title: 'Kariyer Ritmi',
            subtitle: 'Yapıt sayısı, yıllara göre gruplu',
            child: SizedBox(
              height: 190,
              child: _ActivityBarChart(
                buckets: stats.activityBuckets,
                color: primary,
              ),
            ),
          ),
        const SizedBox(height: 14),

        // ---- 3. Puan trendi (line chart) ----
        if (stats.ratingTrend.length >= 3)
          _SectionCard(
            title: 'Puan Trendi',
            subtitle: 'Yapımların ortalama TMDB puanı, dönemsel',
            child: SizedBox(
              height: 190,
              child: _RatingLineChart(
                buckets: stats.ratingTrend,
                color: secondary,
              ),
            ),
          ),
        const SizedBox(height: 14),

        // ---- 4. Dağılım pie'ları ----
        _SectionCard(
          title: 'Dağılım',
          child: Row(
            children: [
              Expanded(
                child: _PieBlock(
                  title: 'Yapım Türü',
                  colorA: primary,
                  colorB: primary.withValues(alpha: 0.45),
                  labelA: 'Film',
                  labelB: 'Dizi',
                  countA: stats.movieCount,
                  countB: stats.tvCount,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PieBlock(
                  title: 'Rol Türü',
                  colorA: secondary,
                  colorB: secondary.withValues(alpha: 0.45),
                  labelA: 'Oyunculuk',
                  labelB: 'Ekip',
                  countA: stats.castCredits,
                  countB: stats.crewCredits,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- 5. Puan histogramı ----
        _SectionCard(
          title: 'Puan Dağılımı',
          subtitle:
              '${stats.ratedCreditCount} yapımda ortalama puan '
              '${stats.avgRating?.toStringAsFixed(1) ?? '-'} (medyan '
              '${stats.medianRating?.toStringAsFixed(1) ?? '-'})',
          child: Column(
            children: [
              for (final bucket in stats.ratingHistogram)
                _NamedBarRow(
                  label: bucket.label,
                  count: bucket.count,
                  maxCount: stats.ratingHistogram
                      .map((b) => b.count)
                      .reduce((a, b) => a > b ? a : b),
                  barColor: primary.withValues(alpha: 0.7),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- 6. Tür dağılımı ----
        if (stats.genreCounts.isNotEmpty)
          _SectionCard(
            title: 'Tür Dağılımı',
            subtitle: 'En çok yer aldığı türler',
            child: Column(
              children: [
                for (final g in stats.genreCounts)
                  _NamedBarRow(
                    label: g.label,
                    count: g.count,
                    maxCount: stats.genreCounts.first.count,
                    barColor: secondary.withValues(alpha: 0.7),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        // ---- 7. Ekip departmanları ----
        if (stats.crewCredits > 0 && stats.departmentCounts.isNotEmpty)
          _SectionCard(
            title: 'Ekip Rolü',
            subtitle: 'Yapım ekibindeki departmanları',
            child: Column(
              children: [
                for (final d in stats.departmentCounts)
                  _NamedBarRow(
                    label: d.label,
                    count: d.count,
                    maxCount: stats.departmentCounts.first.count,
                    barColor: primary.withValues(alpha: 0.55),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        // ---- 8. Dil dağılımı ----
        if (stats.languageCounts.isNotEmpty)
          _SectionCard(
            title: 'Yapım Dilleri',
            child: Column(
              children: [
                for (final l in stats.languageCounts)
                  _NamedBarRow(
                    label: l.label,
                    count: l.count,
                    maxCount: stats.languageCounts.first.count,
                    barColor: secondary.withValues(alpha: 0.5),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        // ---- 9. Tekrarlayan karakterler ----
        if (stats.characterCounts.isNotEmpty)
          _SectionCard(
            title: 'Sık Canlandırdığı Karakterler',
            subtitle: '2 ve üzeri yapımda oynadığı roller',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in stats.characterCounts)
                  TagPill(
                    label: '${c.label} ×${c.count}',
                    bgColor: primary.withValues(alpha: 0.12),
                    fgColor: primary,
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        // ---- 10. Top listeler (poster kartları; detaya yönlendirir) ----
        if (stats.topRated.isNotEmpty)
          _SectionCard(
            title: 'En Yüksek Puanlı Yapımları',
            subtitle: 'En az 100 puan almış oyunculuk yapımları',
            child: _PosterCarousel(
              items: stats.topRated,
              showRatingBadge: true,
            ),
          ),
        const SizedBox(height: 14),
        if (stats.mostPopular.isNotEmpty)
          _SectionCard(
            title: 'En Çok Konuşulan Yapımları',
            subtitle: 'TMDB popülerlik sırasına göre',
            child: _PosterCarousel(items: stats.mostPopular),
          ),
        const SizedBox(height: 14),
        if (stats.topSeries.isNotEmpty)
          _SectionCard(
            title: 'En Çok Bölüm Oynadığı Diziler',
            subtitle: 'Toplam ${stats.totalEpisodes} bölüm (oyunculuk)',
            child: _PosterCarousel(
              items: stats.topSeries,
              badgeBuilder: (s) => '${s.episodeCount} bölüm',
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Grafikler
// ---------------------------------------------------------------------------

/// Kariyer ritmi: dönemlere göre yapıt sayısı bar grafiği.
class _ActivityBarChart extends StatelessWidget {
  const _ActivityBarChart({required this.buckets, required this.color});

  final List<CareerBucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxCount = buckets
        .map((b) => b.count)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return BarChart(
      BarChartData(
        maxY: maxCount < 3 ? 3 : (maxCount * 1.15).ceilToDouble(),
        barGroups: [
          for (var i = 0; i < buckets.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: buckets[i].count.toDouble(),
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                  color: color,
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: maxCount > 20 ? null : 1,
              getTitlesWidget: (value, meta) {
                if (value <= 0 || value % 1 != 0) {
                  return const SizedBox.shrink();
                }
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= buckets.length) {
                  return const SizedBox.shrink();
                }
                // Kısa etiket: dilim başlangıç yılının son iki hanesi.
                final y = buckets[i].startYear % 100;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    "'${y.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 9.5),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxCount > 20 ? null : 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Theme.of(context).colorScheme.outlineVariant
                .withValues(alpha: 0.3),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: const BarTouchData(enabled: false),
      ),
    );
  }
}

/// Puan trendi: dönemlere göre ortalama puan çizgi grafiği.
class _RatingLineChart extends StatelessWidget {
  const _RatingLineChart({required this.buckets, required this.color});

  final List<CareerBucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 10,
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < buckets.length; i++)
                FlSpot(i.toDouble(), buckets[i].avgRating!),
            ],
            isCurved: true,
            barWidth: 2.5,
            color: color,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.12),
            ),
          ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 2,
              getTitlesWidget: (value, meta) {
                if (value < 0 || value > 10) return const SizedBox.shrink();
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= buckets.length) {
                  return const SizedBox.shrink();
                }
                final y = buckets[i].startYear % 100;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    "'${y.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 9.5),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
      ),
    );
  }
}

/// Tek dağılım bloğu: başlık + pie + altında iki rakamlı açıklama.
class _PieBlock extends StatelessWidget {
  const _PieBlock({
    required this.title,
    required this.colorA,
    required this.colorB,
    required this.labelA,
    required this.labelB,
    required this.countA,
    required this.countB,
  });

  final String title;
  final Color colorA;
  final Color colorB;
  final String labelA;
  final String labelB;
  final int countA;
  final int countB;

  @override
  Widget build(BuildContext context) {
    final total = (countA + countB).toDouble();
    if (total <= 0) return const SizedBox.shrink();

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 130,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 26,
              sections: [
                if (countA > 0)
                  PieChartSectionData(
                    value: countA.toDouble(),
                    color: colorA,
                    radius: 42,
                    title: '$countA',
                    titleStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                if (countB > 0)
                  PieChartSectionData(
                    value: countB.toDouble(),
                    color: colorB,
                    radius: 42,
                    title: '$countB',
                    titleStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _PieLegend(
          color: colorA,
          label: labelA,
          count: countA,
        ),
        _PieLegend(
          color: colorB,
          label: labelB,
          count: countB,
        ),
      ],
    );
  }
}

class _PieLegend extends StatelessWidget {
  const _PieLegend({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Yardımcı widgetlar
// ---------------------------------------------------------------------------

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: context.scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: context.scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.stats});

  final PersonStats stats;

  @override
  Widget build(BuildContext context) {
    final cells = <(String, String)>[
      ('Yapıt', '${stats.totalCredits}'),
      ('Film', '${stats.movieCount}'),
      ('Dizi', '${stats.tvCount}'),
      ('Oyunculuk', '${stats.castCredits}'),
      ('Ekip', '${stats.crewCredits}'),
      ('Bölüm', '${stats.totalEpisodes}'),
      ('Ort. Puan', stats.avgRating?.toStringAsFixed(1) ?? '–'),
      ('Aktif Yıl',
          (stats.firstYear != null && stats.lastYear != null)
              ? '${stats.lastYear! - stats.firstYear! + 1}'
              : '–'),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.25,
      children: [
        for (final (label, value) in cells)
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerHighest
                  .withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Etiket + yatay bar + sayı satırı (dağılımlar için).
class _NamedBarRow extends StatelessWidget {
  const _NamedBarRow({
    required this.label,
    required this.count,
    required this.maxCount,
    required this.barColor,
  });

  final String label;
  final int count;
  final int maxCount;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final ratio = maxCount <= 0 ? 0.0 : count / maxCount;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(
                    height: 14,
                    color: context.scheme.surfaceContainerHighest,
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.02, 1.0),
                    child: Container(height: 14, color: barColor),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '$count',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Poster kartları (top listeler)
// ---------------------------------------------------------------------------

/// Top listelerdeki yatay poster kaydırmalı satır. Kartlara basınca
/// film/dizi detay sayfası açılır (PersonCreditCard ile aynı rotalar).
class _PosterCarousel extends StatelessWidget {
  const _PosterCarousel({
    required this.items,
    this.showRatingBadge = false,
    this.badgeBuilder,
  });

  final List<CreditSummary> items;
  final bool showRatingBadge;
  final String Function(CreditSummary)? badgeBuilder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 224,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          return _PosterCard(
            summary: items[index],
            showRatingBadge: showRatingBadge,
            badgeLabel: badgeBuilder?.call(items[index]),
          );
        },
      ),
    );
  }
}

/// Tek poster kartı: poster + puan rozeti + ad + yıl (+ opsiyonel rozet).
class _PosterCard extends StatelessWidget {
  const _PosterCard({
    required this.summary,
    this.showRatingBadge = false,
    this.badgeLabel,
  });

  final CreditSummary summary;
  final bool showRatingBadge;
  final String? badgeLabel;

  /// Poster kartına basınca ilgili detay sayfası: dizi ise dizi detayı,
  /// değilse film detayı (id'si olmayan kartlar tıklanamaz).
  void _openDetail() {
    final id = summary.id;
    if (id == null || id <= 0) return;

    if (summary.isTv) {
      Get.toNamed(
        '${AppRoutes.tvSeriesDetail}?seriesId=$id',
        arguments: <String, Object?>{
          'seriesId': id,
          'mediaType': 'tv',
          'title': summary.title,
        },
      );
      return;
    }

    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=$id',
      arguments: <String, Object?>{
        'movieId': id,
        'mediaType': 'movie',
        'title': summary.title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final canOpen = (summary.id ?? 0) > 0;
    final rating = summary.rating;

    return SizedBox(
      width: 106,
      child: InkWell(
        onTap: canOpen ? _openDetail : null,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster + puan rozeti
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 106,
                    height: 150,
                    child: TmdbImage(
                      path: summary.posterPath,
                      size: 'w185',
                      icon: summary.isTv
                          ? Icons.tv_outlined
                          : Icons.movie_outlined,
                    ),
                  ),
                ),
                if (showRatingBadge && rating != null && rating > 0)
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: context.appColors.star,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // FİLM / DİZİ etiketi: posterin sol üstünde, Yapımlar
                // sekmesindeki kartlarla aynı badge renk kodu.
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: summary.isTv
                          ? context.appColors.seriesBadgeBg
                          : context.appColors.movieBadgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      summary.isTv ? 'DİZİ' : 'FİLM',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: summary.isTv
                            ? context.appColors.seriesBadgeFg
                            : context.appColors.movieBadgeFg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              summary.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              badgeLabel ??
                  (summary.year != null ? '${summary.year}' : ''),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

