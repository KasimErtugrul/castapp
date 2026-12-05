// lib/data/models/person_list_model.dart
import 'dart:convert';

// ---- Güvenli dönüştürücüler (PostgREST numeric alanları sayı ya da string gelebilir) ----
double? _asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _asInt(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

bool? _asBool(Object? v) => v is bool ? v : null;

String? _asString(Object? v) => v is String && v.isNotEmpty ? v : null;

List<String> _asStringList(Object? v) =>
    v is List ? v.whereType<String>().toList() : const <String>[];

List<int> _asIntList(Object? v) =>
    v is List ? v.map(_asInt).whereType<int>().toList() : const <int>[];

/// get_top_people RPC'sinden dönen tek satır = 1 kişi (+ bilinen yapımları).
class PersonListModel {
  // ---- Kişi (TMDB person) ----
  final int personId;
  final String personName;
  final String? originalName;
  final int? gender; // 0: belirtilmemiş, 1: kadın, 2: erkek, 3: non-binary
  final bool adult;
  final double? popularity;
  final String? knownForDepartment;
  final String? profilePath;

  // ---- Öne çıkan (ilk) yapım: eski alanlar, geriye uyumluluk için ----
  final int? titleId;
  final String? title;
  final String? mediaType; // movie | tv
  final String? contentType; // film | dizi
  final String? posterPath;
  final String? origin; // yerli | yabanci

  // ---- Kişinin TÜM bilinen yapımları (tüm TMDB alanlarıyla) ----
  final List<KnownForTitle> knownFor;

  // ---- Sayfalama ----
  final int? totalCount;
  final int? page;
  final int? pageSize;
  final bool? hasMore;

  const PersonListModel({
    required this.personId,
    required this.personName,
    this.originalName,
    this.gender,
    this.adult = false,
    this.popularity,
    this.knownForDepartment,
    this.profilePath,
    this.titleId,
    this.title,
    this.mediaType,
    this.contentType,
    this.posterPath,
    this.origin,
    this.knownFor = const [],
    this.totalCount,
    this.page,
    this.pageSize,
    this.hasMore,
  });

  factory PersonListModel.fromJson(Map<String, dynamic> json) {
    Object? rawKnownFor = json['known_for'];
    if (rawKnownFor is String) {
      rawKnownFor = jsonDecode(rawKnownFor);
    }

    return PersonListModel(
      personId: _asInt(json['person_id']) ?? 0,
      personName: _asString(json['person_name']) ?? '',
      originalName: _asString(json['original_name']),
      gender: _asInt(json['gender']),
      adult: _asBool(json['adult']) ?? false,
      popularity: _asDouble(json['popularity']),
      knownForDepartment: _asString(json['known_for_department']),
      profilePath: _asString(json['profile_path']),
      titleId: _asInt(json['title_id']),
      title: _asString(json['title']),
      mediaType: _asString(json['media_type']),
      contentType: _asString(json['content_type']),
      posterPath: _asString(json['poster_path']),
      origin: _asString(json['origin']),
      knownFor: rawKnownFor is List
          ? rawKnownFor
              .whereType<Map>()
              .map((e) => KnownForTitle.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      totalCount: _asInt(json['total_count']),
      page: _asInt(json['page']),
      pageSize: _asInt(json['page_size']),
      hasMore: _asBool(json['has_more']),
    );
  }
}

/// Kişinin bilinen bir yapımı (film/dizi). TMDB known_for alanlarının tamamı.
class KnownForTitle {
  final int id;
  final String mediaType; // movie | tv
  final String? contentType; // film | dizi
  final String title;
  final String? originalTitle;
  final String? originalLanguage;
  final String? overview;
  final String? overviewLang; // 'tr' veya 'en' (Türkçe yoksa İngilizce yedek)
  final DateTime? releaseDate; // filmde release_date, dizide first_air_date
  final String? posterPath;
  final String? backdropPath;
  final double? voteAverage;
  final int? voteCount;
  final double? popularity;
  final bool? video;
  final bool softcore;
  final bool adult;
  final List<String> originCountry;
  final String? origin; // yerli | yabanci
  final List<int> genreIds;
  final List<String> genres; // Türkçe tür adları
  final int? position;

  const KnownForTitle({
    required this.id,
    required this.mediaType,
    required this.title,
    this.contentType,
    this.originalTitle,
    this.originalLanguage,
    this.overview,
    this.overviewLang,
    this.releaseDate,
    this.posterPath,
    this.backdropPath,
    this.voteAverage,
    this.voteCount,
    this.popularity,
    this.video,
    this.softcore = false,
    this.adult = false,
    this.originCountry = const [],
    this.origin,
    this.genreIds = const [],
    this.genres = const [],
    this.position,
  });

  factory KnownForTitle.fromJson(Map<String, dynamic> json) {
    final rawDate = _asString(json['release_date']);

    // id alanı RPC'ye göre farklı isimde gelebilir; sırayla dene ki
    // detay sayfalarına geçişte id=0 (tıklanamaz kart) durumu oluşmasın.
    final resolvedId =
        _asInt(json['id']) ??
        _asInt(json['title_id']) ??
        _asInt(json['tmdb_id']) ??
        0;

    return KnownForTitle(
      id: resolvedId,
      mediaType: _asString(json['media_type']) ?? 'movie',
      contentType: _asString(json['content_type']),
      title: _asString(json['title']) ?? '',
      originalTitle: _asString(json['original_title']),
      originalLanguage: _asString(json['original_language']),
      overview: _asString(json['overview']),
      overviewLang: _asString(json['overview_lang']),
      releaseDate: rawDate == null ? null : DateTime.tryParse(rawDate),
      posterPath: _asString(json['poster_path']),
      backdropPath: _asString(json['backdrop_path']),
      voteAverage: _asDouble(json['vote_average']),
      voteCount: _asInt(json['vote_count']),
      popularity: _asDouble(json['popularity']),
      video: _asBool(json['video']),
      softcore: _asBool(json['softcore']) ?? false,
      adult: _asBool(json['adult']) ?? false,
      originCountry: _asStringList(json['origin_country']),
      origin: _asString(json['origin']),
      genreIds: _asIntList(json['genre_ids']),
      genres: _asStringList(json['genres']),
      position: _asInt(json['position']),
    );
  }
}