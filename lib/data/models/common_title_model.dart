import 'person_search_model.dart';

class CommonTitleModel {
  const CommonTitleModel({
    required this.titleId,
    required this.mediaType,
    required this.title,
    this.originalTitle,
    this.overview,
    this.releaseDate,
    this.posterPath,
    this.backdropPath,
    this.voteAverage,
    this.voteCount,
    this.popularity,
    this.genreIds = const [],
    this.people = const [],
  });

  final int titleId;
  final String mediaType; // artık yalnızca 'movie'
  final String title;
  final String? originalTitle;
  final String? overview;
  final DateTime? releaseDate;
  final String? posterPath;
  final String? backdropPath;
  final double? voteAverage;
  final int? voteCount;
  final double? popularity;
  final List<int> genreIds;
  final List<PersonSearchModel> people;

  bool get isMovie => mediaType == 'movie';

  CommonTitleModel copyWith({List<PersonSearchModel>? people}) {
    return CommonTitleModel(
      titleId: titleId,
      mediaType: mediaType,
      title: title,
      originalTitle: originalTitle,
      overview: overview,
      releaseDate: releaseDate,
      posterPath: posterPath,
      backdropPath: backdropPath,
      voteAverage: voteAverage,
      voteCount: voteCount,
      popularity: popularity,
      genreIds: genreIds,
      people: people ?? this.people,
    );
  }

  factory CommonTitleModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['title_id'] ?? json['id'];
    final rawTitle = json['title'] ?? json['name'];
    final rawOriginalTitle = json['original_title'] ?? json['original_name'];
    final rawDate = json['release_date'] ?? json['first_air_date'];

    return CommonTitleModel(
      titleId: (rawId as num).toInt(),
      mediaType: (json['media_type'] as String?) ?? 'movie',
      title: rawTitle as String? ?? '',
      originalTitle: rawOriginalTitle as String?,
      overview: json['overview'] as String?,
      releaseDate: rawDate == null || rawDate.toString().isEmpty
          ? null
          : DateTime.tryParse(rawDate.toString()),
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      popularity: (json['popularity'] as num?)?.toDouble(),
      genreIds: ((json['genre_ids'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      people: ((json['people'] as List?) ?? const [])
          .map(
            (e) => PersonSearchModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}