import 'dart:convert';

class MovieDetailVideosAllLangVideosModel {
    final int? id;
    final List<MovieDetailVideosAllLangVideosResultModel>? results;

    MovieDetailVideosAllLangVideosModel({
        this.id,
        this.results,
    });

    MovieDetailVideosAllLangVideosModel copyWith({
        int? id,
        List<MovieDetailVideosAllLangVideosResultModel>? results,
    }) => 
        MovieDetailVideosAllLangVideosModel(
            id: id ?? this.id,
            results: results ?? this.results,
        );

    factory MovieDetailVideosAllLangVideosModel.fromRawJson(String str) => MovieDetailVideosAllLangVideosModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieDetailVideosAllLangVideosModel.fromJson(Map<String, dynamic> json) => MovieDetailVideosAllLangVideosModel(
        id: json["id"],
        results: json["results"] == null ? [] : List<MovieDetailVideosAllLangVideosResultModel>.from(json["results"]!.map((x) => MovieDetailVideosAllLangVideosResultModel.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "results": results == null ? [] : List<dynamic>.from(results!.map((x) => x.toJson())),
    };
}

class MovieDetailVideosAllLangVideosResultModel {
    final String? iso6391;
    final String? iso31661;
    final String? name;
    final String? key;
    final String? site;
    final int? size;
    final String? type;
    final bool? official;
    final String? id;
    final DateTime? publishedAt;

    MovieDetailVideosAllLangVideosResultModel({
        this.iso6391,
        this.iso31661,
        this.name,
        this.key,
        this.site,
        this.size,
        this.type,
        this.official,
        this.id,
        this.publishedAt,
    });

    MovieDetailVideosAllLangVideosResultModel copyWith({
        String? iso6391,
        String? iso31661,
        String? name,
        String? key,
        String? site,
        int? size,
        String? type,
        bool? official,
        String? id,
        DateTime? publishedAt,
    }) => 
        MovieDetailVideosAllLangVideosResultModel(
            iso6391: iso6391 ?? this.iso6391,
            iso31661: iso31661 ?? this.iso31661,
            name: name ?? this.name,
            key: key ?? this.key,
            site: site ?? this.site,
            size: size ?? this.size,
            type: type ?? this.type,
            official: official ?? this.official,
            id: id ?? this.id,
            publishedAt: publishedAt ?? this.publishedAt,
        );

    factory MovieDetailVideosAllLangVideosResultModel.fromRawJson(String str) => MovieDetailVideosAllLangVideosResultModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieDetailVideosAllLangVideosResultModel.fromJson(Map<String, dynamic> json) => MovieDetailVideosAllLangVideosResultModel(
        iso6391: json["iso_639_1"],
        iso31661: json["iso_3166_1"],
        name: json["name"],
        key: json["key"],
        site: json["site"],
        size: json["size"],
        type: json["type"],
        official: json["official"],
        id: json["id"],
        publishedAt: json["published_at"] == null ? null : DateTime.parse(json["published_at"]),
    );

    Map<String, dynamic> toJson() => {
        "iso_639_1": iso6391,
        "iso_3166_1": iso31661,
        "name": name,
        "key": key,
        "site": site,
        "size": size,
        "type": type,
        "official": official,
        "id": id,
        "published_at": publishedAt?.toIso8601String(),
    };
}
