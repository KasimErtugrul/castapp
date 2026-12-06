// lib/presentations/ui/person_detail/stats/person_stats_analyzer.dart
// Kişi istatistikleri: combined credits (cast + crew) üzerinden saf hesap.
// Flutter'a bağımlı DEĞİL; ayrıca test edilebilir. UI (person_stats_tab)
// yalnızca buradaki hazır modelleri çizer.

import '../../../../data/models/person_detail_model.dart';

/// Tek bir kategori sayımı (tür, dil, departman, karakter...).
class NamedCount {
  const NamedCount({required this.label, required this.count});

  final String label;
  final int count;
}

/// 5 (ya da 10) yıllık kariyer dilimi.
class CareerBucket {
  const CareerBucket({
    required this.startYear,
    required this.endYear,
    required this.count,
    this.avgRating,
  });

  final int startYear;
  final int endYear;
  final int count;
  final double? avgRating;

  String get label => '$startYear–${endYear - 1}';
}

/// Puan aralığı histogramı dilimi.
class RatingBucket {
  const RatingBucket({required this.label, required this.count});

  final String label;
  final int count;
}

/// Kartlarda/listelerde tek yapıt satırı.
class CreditSummary {
  const CreditSummary({
    required this.id,
    required this.title,
    required this.mediaType,
    this.year,
    this.rating,
    this.voteCount,
    this.popularity,
    this.posterPath,
    this.character,
    this.job,
    this.episodeCount,
  });

  final int? id;
  final String title;
  final String mediaType; // movie | tv
  final int? year;
  final double? rating;
  final int? voteCount;
  final double? popularity;
  final String? posterPath;
  final String? character;
  final String? job;
  final int? episodeCount;

  bool get isTv => mediaType == 'tv';
}

/// Analiz sonucunun tamamı.
class PersonStats {
  const PersonStats({
    required this.totalCredits,
    required this.castCredits,
    required this.crewCredits,
    required this.movieCount,
    required this.tvCount,
    required this.ratedCreditCount,
    required this.avgRating,
    required this.medianRating,
    required this.totalEpisodes,
    required this.firstYear,
    required this.lastYear,
    required this.activityBuckets,
    required this.ratingHistogram,
    required this.ratingTrend,
    required this.genreCounts,
    required this.departmentCounts,
    required this.jobCounts,
    required this.languageCounts,
    required this.characterCounts,
    required this.topRated,
    required this.mostPopular,
    required this.topSeries,
    required this.careerStartYear,
    required this.careerStartTitle,
  });

  final int totalCredits;
  final int castCredits;
  final int crewCredits;
  final int movieCount;
  final int tvCount;
  final int ratedCreditCount;
  final double? avgRating;
  final double? medianRating;
  final int totalEpisodes;
  final int? firstYear;
  final int? lastYear;
  final List<CareerBucket> activityBuckets;
  final List<RatingBucket> ratingHistogram;
  final List<CareerBucket> ratingTrend;
  final List<NamedCount> genreCounts;
  final List<NamedCount> departmentCounts;
  final List<NamedCount> jobCounts;
  final List<NamedCount> languageCounts;
  final List<NamedCount> characterCounts;
  final List<CreditSummary> topRated;
  final List<CreditSummary> mostPopular;
  final List<CreditSummary> topSeries;
  final int? careerStartYear;
  final String? careerStartTitle;

  bool get hasData => totalCredits > 0;
}

/// TMDB film + dizi tür id'leri (sabit sözlük; ağır ekstra istek
/// gerektirmemesi için gömülüdür).
const Map<int, String> tmdbGenreLabels = {
  // Film
  28: 'Aksiyon', 12: 'Macera', 16: 'Animasyon', 35: 'Komedi',
  80: 'Suç', 99: 'Belgesel', 18: 'Dram', 10751: 'Aile',
  14: 'Fantastik', 36: 'Tarih', 27: 'Korku',
  10402: 'Müzik', 9648: 'Gizem', 10749: 'Romantik',
  878: 'Bilim Kurgu', 10770: 'TV Filmi', 53: 'Gerilim',
  10752: 'Savaş', 37: 'Western',
  // Dizi
  10759: 'Aksiyon & Macera', 10762: 'Çocuk', 10763: 'Haber',
  10764: 'Gerçeklik', 10765: 'Bilim Kurgu & Fantastik',
  10766: 'Pembe Dizi', 10767: 'Talk', 10768: 'Savaş & Politika',
};

/// Yaygın orijinal dil kodları.
const Map<String, String> languageLabels = {
  'tr': 'Türkçe',
  'en': 'İngilizce',
  'es': 'İspanyolca',
  'fr': 'Fransızca',
  'de': 'Almanca',
  'it': 'İtalyanca',
  'ja': 'Japonca',
  'ko': 'Korece',
  'zh': 'Çince',
  'ru': 'Rusça',
  'hi': 'Hintçe',
  'pt': 'Portekizce',
  'ar': 'Arapça',
  'fa': 'Farsça',
  'sv': 'İsveççe',
  'da': 'Danca',
  'no': 'Norveççe',
  'nl': 'Felemenkçe',
  'pl': 'Lehçe',
  'th': 'Tayca',
  'cs': 'Çekçe',
  'fi': 'Fince',
  'he': 'İbranice',
  'el': 'Yunanca',
  'hu': 'Macarca',
  'ro': 'Rumence',
  'uk': 'Ukraynaca',
};

const Map<String, String> crewDepartmentLabels = {
  'Directing': 'Yönetmenlik',
  'Writing': 'Yazarlık',
  'Production': 'Yapımcılık',
  'Sound': 'Ses',
  'Camera': 'Kamera',
  'Editing': 'Kurgu',
  'Art': 'Sanat',
  'Crew': 'Ekip',
  'Costume & Make-Up': 'Kostüm ve Makyaj',
  'Visual Effects': 'Görsel Efekt',
  'Lighting': 'Işık',
  'Creator': 'Yaratıcı',
};

/// CombinedCredits'ten tüm istatistikleri hesaplar.
PersonStats analyzePersonStats(CombinedCredits? credits) {
  final cast = credits?.cast ?? const <Cast>[];
  final crew = credits?.crew ?? const <Cast>[];
  final all = [...cast, ...crew];

  final castCredits = cast.length;
  final crewCredits = crew.length;

  int movieCount = 0;
  int tvCount = 0;
  final ratings = <double>[];
  int totalEpisodes = 0;

  final dated = <Cast, int>{}; // kredi -> yıl
  final genreCounter = <int, int>{};
  final departmentCounter = <String, int>{};
  final jobCounter = <String, int>{};
  final languageCounter = <String, int>{};
  final characterCounter = <String, int>{};

  for (final c in all) {
    final isTv = c.mediaType == 'tv';
    if (isTv) {
      tvCount++;
    } else {
      movieCount++;
    }

    // Yıl (film: release_date, dizi: first_air_date)
    final dateStr = isTv ? c.firstAirDate : c.releaseDate;
    final year = _parseYear(dateStr);
    if (year != null) dated[c] = year;

    // Türler
    for (final g in c.genreIds ?? const <int>[]) {
      genreCounter[g] = (genreCounter[g] ?? 0) + 1;
    }

    // Dil
    final lang = c.originalLanguage?.trim();
    if (lang != null && lang.isNotEmpty) {
      languageCounter[lang] = (languageCounter[lang] ?? 0) + 1;
    }

    // Oyunculuk: karakter tekrarları, bölüm sayısı
    if (cast.contains(c)) {
      final character = c.character?.trim();
      if (character != null && character.isNotEmpty) {
        characterCounter[character] = (characterCounter[character] ?? 0) + 1;
      }
      if (isTv) totalEpisodes += c.episodeCount ?? 0;
    }

    // Ekip: departman + iş
    if (crew.contains(c)) {
      final dept = c.department?.trim();
      if (dept != null && dept.isNotEmpty) {
        departmentCounter[dept] = (departmentCounter[dept] ?? 0) + 1;
      }
      final job = c.job?.trim();
      if (job != null && job.isNotEmpty) {
        jobCounter[job] = (jobCounter[job] ?? 0) + 1;
      }
    }

    // Puan (anlamlı puanlar: en az 5 oy)
    final rating = c.voteAverage;
    if (rating != null && (c.voteCount ?? 0) >= 5) ratings.add(rating);
  }

  // ---- Kariyer yılları ----
  final years = dated.values.toList()..sort();
  final firstYear = years.isEmpty ? null : years.first;
  final lastYear = years.isEmpty ? null : years.last;
  final activeYears = (firstYear != null && lastYear != null)
      ? lastYear - firstYear + 1
      : null;

  // İlk yapıt (en eski tarihli kredi)
  String? careerStartTitle;
  if (dated.isNotEmpty) {
    Cast? firstCredit;
    int? firstY;
    dated.forEach((credit, year) {
      if (firstY == null || year < firstY!) {
        firstY = year;
        firstCredit = credit;
      }
    });
    careerStartTitle = _titleOf(firstCredit);
  }

  // ---- Kariyer dilimleri (5 ya da 10 yıllık) ----
  final activityBuckets = <CareerBucket>[];
  final ratingTrend = <CareerBucket>[];
  if (firstYear != null && lastYear != null) {
    final bucketSize = activeYears! > 48 ? 10 : 5;
    var start = firstYear - (firstYear % bucketSize);
    final end = lastYear + 1;
    while (start < end) {
      final stop = start + bucketSize;
      final inBucket = dated.entries
          .where((e) => e.value >= start && e.value < stop)
          .toList();
      if (inBucket.isNotEmpty || start + bucketSize > lastYear) {
        final bucketRatings = inBucket
            .map((e) => e.key.voteAverage)
            .whereType<double>()
            .toList();
        activityBuckets.add(
          CareerBucket(
            startYear: start,
            endYear: stop,
            count: inBucket.length,
            avgRating: bucketRatings.isEmpty
                ? null
                : bucketRatings.reduce((a, b) => a + b) / bucketRatings.length,
          ),
        );
        ratingTrend.add(activityBuckets.last);
      }
      start = stop;
    }
    // Trend grafiği için puanı olmayan dilimleri at
    ratingTrend.removeWhere((b) => b.avgRating == null);
  }

  // ---- Puan histogramı ----
  final ratingHistogram = <RatingBucket>[
    RatingBucket(label: '5 altı', count: ratings.where((r) => r < 5).length),
    RatingBucket(
      label: '5–6',
      count: ratings.where((r) => r >= 5 && r < 6).length,
    ),
    RatingBucket(
      label: '6–7',
      count: ratings.where((r) => r >= 6 && r < 7).length,
    ),
    RatingBucket(
      label: '7–8',
      count: ratings.where((r) => r >= 7 && r < 8).length,
    ),
    RatingBucket(label: '8+', count: ratings.where((r) => r >= 8).length),
  ];

  // ---- Top listeler ----
  CreditSummary summaryOf(Cast c) => CreditSummary(
    id: c.id,
    title: _titleOf(c) ?? 'Bilinmeyen',
    mediaType: c.mediaType ?? 'movie',
    year: _parseYear(c.mediaType == 'tv' ? c.firstAirDate : c.releaseDate),
    rating: c.voteAverage,
    voteCount: c.voteCount,
    popularity: c.popularity,
    posterPath: c.posterPath,
    character: c.character,
    job: c.job,
    episodeCount: c.episodeCount,
  );

  final castSummaries = cast.map(summaryOf).toList();

  final topRated = [...castSummaries]
    ..removeWhere((s) => (s.voteCount ?? 0) < 100)
    ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));

  final mostPopular = [...castSummaries]
    ..sort((a, b) => (b.popularity ?? 0).compareTo(a.popularity ?? 0));

  final topSeries = [...castSummaries]
    ..removeWhere((s) => !s.isTv || (s.episodeCount ?? 0) <= 0)
    ..sort((a, b) => (b.episodeCount ?? 0).compareTo(a.episodeCount ?? 0));

  // ---- Sıralı kategoriler ----
  List<NamedCount> top(
    Map<String, int> map, {
    String Function(String)? labeler,
  }) {
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .take(8)
        .map(
          (e) => NamedCount(
            label: labeler != null ? labeler(e.key) : e.key,
            count: e.value,
          ),
        )
        .toList();
  }

  final genreCounts = genreCounter.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final genreList = genreCounts
      .take(8)
      .map(
        (e) => NamedCount(
          label: tmdbGenreLabels[e.key] ?? 'Tür #${e.key}',
          count: e.value,
        ),
      )
      .toList();

  // Karakterler: en az 2 kez oynananlar, ilk 5
  final characterEntries =
      characterCounter.entries.where((e) => e.value >= 2).toList()
        ..sort((a, b) => b.value.compareTo(a.value));
  final characterList = characterEntries
      .take(5)
      .map((e) => NamedCount(label: e.key, count: e.value))
      .toList();

  return PersonStats(
    totalCredits: all.length,
    castCredits: castCredits,
    crewCredits: crewCredits,
    movieCount: movieCount,
    tvCount: tvCount,
    ratedCreditCount: ratings.length,
    avgRating: ratings.isEmpty
        ? null
        : ratings.reduce((a, b) => a + b) / ratings.length,
    medianRating: _median(ratings),
    totalEpisodes: totalEpisodes,
    firstYear: firstYear,
    lastYear: lastYear,
    activityBuckets: activityBuckets,
    ratingHistogram: ratingHistogram,
    ratingTrend: ratingTrend,
    genreCounts: genreList,
    departmentCounts: top(
      departmentCounter,
      labeler: (d) => crewDepartmentLabels[d] ?? d,
    ),
    jobCounts: top(jobCounter),
    languageCounts: top(
      languageCounter,
      labeler: (c) => languageLabels[c] ?? c.toUpperCase(),
    ),
    characterCounts: characterList,
    topRated: topRated.take(5).toList(),
    mostPopular: mostPopular.take(5).toList(),
    topSeries: topSeries.take(5).toList(),
    careerStartYear: firstYear,
    careerStartTitle: careerStartTitle,
  );
}

String? _titleOf(Cast? c) =>
    c?.title ?? c?.name ?? c?.originalTitle ?? c?.originalName;

int? _parseYear(String? date) {
  if (date == null || date.length < 4) return null;
  return int.tryParse(date.substring(0, 4));
}

double? _median(List<double> values) {
  if (values.isEmpty) return null;
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  if (sorted.length.isOdd) return sorted[mid];
  return (sorted[mid - 1] + sorted[mid]) / 2;
}
