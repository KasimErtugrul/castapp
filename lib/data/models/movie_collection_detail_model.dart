import 'dart:convert';

class MovieCollectionDetailModel {
    final int? id;
    final String? name;
    final String? originalLanguage;
    final String? originalName;
    final String? overview;
    final String? posterPath;
    final String? backdropPath;
    final List<Part>? parts;

    MovieCollectionDetailModel({
        this.id,
        this.name,
        this.originalLanguage,
        this.originalName,
        this.overview,
        this.posterPath,
        this.backdropPath,
        this.parts,
    });

    MovieCollectionDetailModel copyWith({
        int? id,
        String? name,
        String? originalLanguage,
        String? originalName,
        String? overview,
        String? posterPath,
        String? backdropPath,
        List<Part>? parts,
    }) => 
        MovieCollectionDetailModel(
            id: id ?? this.id,
            name: name ?? this.name,
            originalLanguage: originalLanguage ?? this.originalLanguage,
            originalName: originalName ?? this.originalName,
            overview: overview ?? this.overview,
            posterPath: posterPath ?? this.posterPath,
            backdropPath: backdropPath ?? this.backdropPath,
            parts: parts ?? this.parts,
        );

    factory MovieCollectionDetailModel.fromRawJson(String str) => MovieCollectionDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieCollectionDetailModel.fromJson(Map<String, dynamic> json) => MovieCollectionDetailModel(
        id: json["id"],
        name: json["name"],
        originalLanguage: json["original_language"],
        originalName: json["original_name"],
        overview: json["overview"],
        posterPath: json["poster_path"],
        backdropPath: json["backdrop_path"],
        parts: json["parts"] == null ? [] : List<Part>.from(json["parts"]!.map((x) => Part.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "original_language": originalLanguage,
        "original_name": originalName,
        "overview": overview,
        "poster_path": posterPath,
        "backdrop_path": backdropPath,
        "parts": parts == null ? [] : List<dynamic>.from(parts!.map((x) => x.toJson())),
    };
}

class Part {
    final bool? adult;
    final String? backdropPath;
    final List<int>? genreIds;
    final int? id;
    final String? title;
    final String? originalLanguage;
    final String? originalTitle;
    final String? overview;
    final double? popularity;
    final String? posterPath;
    final DateTime? releaseDate;
    final bool? softcore;
    final bool? video;
    final double? voteAverage;
    final int? voteCount;
    final String? mediaType;

    Part({
        this.adult,
        this.backdropPath,
        this.genreIds,
        this.id,
        this.title,
        this.originalLanguage,
        this.originalTitle,
        this.overview,
        this.popularity,
        this.posterPath,
        this.releaseDate,
        this.softcore,
        this.video,
        this.voteAverage,
        this.voteCount,
        this.mediaType,
    });

    Part copyWith({
        bool? adult,
        String? backdropPath,
        List<int>? genreIds,
        int? id,
        String? title,
        String? originalLanguage,
        String? originalTitle,
        String? overview,
        double? popularity,
        String? posterPath,
        DateTime? releaseDate,
        bool? softcore,
        bool? video,
        double? voteAverage,
        int? voteCount,
        String? mediaType,
    }) => 
        Part(
            adult: adult ?? this.adult,
            backdropPath: backdropPath ?? this.backdropPath,
            genreIds: genreIds ?? this.genreIds,
            id: id ?? this.id,
            title: title ?? this.title,
            originalLanguage: originalLanguage ?? this.originalLanguage,
            originalTitle: originalTitle ?? this.originalTitle,
            overview: overview ?? this.overview,
            popularity: popularity ?? this.popularity,
            posterPath: posterPath ?? this.posterPath,
            releaseDate: releaseDate ?? this.releaseDate,
            softcore: softcore ?? this.softcore,
            video: video ?? this.video,
            voteAverage: voteAverage ?? this.voteAverage,
            voteCount: voteCount ?? this.voteCount,
            mediaType: mediaType ?? this.mediaType,
        );

    factory Part.fromRawJson(String str) => Part.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Part.fromJson(Map<String, dynamic> json) => Part(
        adult: json["adult"],
        backdropPath: json["backdrop_path"],
        genreIds: json["genre_ids"] == null ? [] : List<int>.from(json["genre_ids"]!.map((x) => x)),
        id: json["id"],
        title: json["title"],
        originalLanguage: json["original_language"],
        originalTitle: json["original_title"],
        overview: json["overview"],
        popularity: json["popularity"]?.toDouble(),
        posterPath: json["poster_path"],
        releaseDate: json["release_date"] == null ? null : DateTime.parse(json["release_date"]),
        softcore: json["softcore"],
        video: json["video"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        mediaType: json["media_type"],
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "backdrop_path": backdropPath,
        "genre_ids": genreIds == null ? [] : List<dynamic>.from(genreIds!.map((x) => x)),
        "id": id,
        "title": title,
        "original_language": originalLanguage,
        "original_title": originalTitle,
        "overview": overview,
        "popularity": popularity,
        "poster_path": posterPath,
        "release_date": releaseDate == null ? null : "${releaseDate!.year.toString().padLeft(4, '0')}-${releaseDate!.month.toString().padLeft(2, '0')}-${releaseDate!.day.toString().padLeft(2, '0')}",
        "softcore": softcore,
        "video": video,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "media_type": mediaType,
    };
}
