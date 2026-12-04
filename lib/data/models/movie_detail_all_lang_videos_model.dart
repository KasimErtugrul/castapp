// lib/data/models/movie_detail_all_lang_videos_model.dart
// /movie/{id}/videos?include_video_language=... yanıtının modeli.
// Video kayıtları film detay modelindeki MovieDetailResult ile aynı şemada
// olduğu için onun sınıfı yeniden kullanılır.
import 'dart:convert';

import 'movie_detail_model.dart' show MovieDetailResult;

class MovieDetailVideosAllLangVideosModel {
    final List<MovieDetailResult>? results;

    MovieDetailVideosAllLangVideosModel({this.results});

    MovieDetailVideosAllLangVideosModel copyWith({
        List<MovieDetailResult>? results,
    }) =>
        MovieDetailVideosAllLangVideosModel(
            results: results ?? this.results,
        );

    factory MovieDetailVideosAllLangVideosModel.fromRawJson(String str) =>
        MovieDetailVideosAllLangVideosModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieDetailVideosAllLangVideosModel.fromJson(
        Map<String, dynamic> json,
    ) =>
        MovieDetailVideosAllLangVideosModel(
            results: json["results"] == null
                ? []
                : List<MovieDetailResult>.from(
                    json["results"]!.map((x) => MovieDetailResult.fromJson(x)),
                ),
        );

    Map<String, dynamic> toJson() => {
        "results": results == null
            ? []
            : List<dynamic>.from(results!.map((x) => x.toJson())),
    };
}
