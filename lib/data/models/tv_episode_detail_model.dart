import 'dart:convert';

import 'movie_detail_model.dart';
import 'tv_season_detail_model.dart';

// lib/data/models/tv_episode_detail_model.dart
// TV bölümü detay modeli. /tv/{series_id}/season/{season_number}/
// episode/{episode_number} ucu + append_to_response: credits,
// external_ids, images, videos.
//
// Ortak sınıflar (Credits, Cast, ExternalIds, Backdrop, Videos,
// MovieDetailResult) movie_detail_model.dart'tan; sezon/bölüm crew ve
// guest_star sınıfları (TvSeasonCrewMember, TvSeasonGuestStar)
// tv_season_detail_model.dart'tan alınır.
// Sadece bölüme özel sınıflar burada tanımlanır.

class TvEpisodeDetailModel {
    final DateTime? airDate;
    final List<TvSeasonCrewMember>? crew;
    final int? episodeNumber;
    final List<TvSeasonGuestStar>? guestStars;
    final String? name;
    final String? overview;
    final int? id;
    final String? productionCode;
    final int? runtime;
    final int? seasonNumber;
    final int? showId;
    final String? stillPath;
    final double? voteAverage;
    final int? voteCount;
    final Credits? credits;
    final ExternalIds? externalIds;
    final TvEpisodeImages? images;
    final Videos? videos;

    TvEpisodeDetailModel({
        this.airDate,
        this.crew,
        this.episodeNumber,
        this.guestStars,
        this.name,
        this.overview,
        this.id,
        this.productionCode,
        this.runtime,
        this.seasonNumber,
        this.showId,
        this.stillPath,
        this.voteAverage,
        this.voteCount,
        this.credits,
        this.externalIds,
        this.images,
        this.videos,
    });

    factory TvEpisodeDetailModel.fromRawJson(String str) => TvEpisodeDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory TvEpisodeDetailModel.fromJson(Map<String, dynamic> json) => TvEpisodeDetailModel(
        airDate: parseJsonDate(json["air_date"]),
        crew: json["crew"] == null ? [] : List<TvSeasonCrewMember>.from(json["crew"]!.map((x) => TvSeasonCrewMember.fromJson(x))),
        episodeNumber: json["episode_number"],
        guestStars: json["guest_stars"] == null ? [] : List<TvSeasonGuestStar>.from(json["guest_stars"]!.map((x) => TvSeasonGuestStar.fromJson(x))),
        name: json["name"],
        overview: json["overview"],
        id: json["id"],
        productionCode: json["production_code"],
        runtime: json["runtime"],
        seasonNumber: json["season_number"],
        showId: json["show_id"],
        stillPath: json["still_path"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        credits: json["credits"] == null ? null : Credits.fromJson(json["credits"]),
        externalIds: json["external_ids"] == null ? null : ExternalIds.fromJson(json["external_ids"]),
        images: json["images"] == null ? null : TvEpisodeImages.fromJson(json["images"]),
        videos: json["videos"] == null ? null : Videos.fromJson(json["videos"]),
    );

    Map<String, dynamic> toJson() => {
        "air_date": airDate?.toIso8601String(),
        "crew": crew == null ? [] : List<dynamic>.from(crew!.map((x) => x.toJson())),
        "episode_number": episodeNumber,
        "guest_stars": guestStars == null ? [] : List<dynamic>.from(guestStars!.map((x) => x.toJson())),
        "name": name,
        "overview": overview,
        "id": id,
        "production_code": productionCode,
        "runtime": runtime,
        "season_number": seasonNumber,
        "show_id": showId,
        "still_path": stillPath,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "credits": credits?.toJson(),
        "external_ids": externalIds?.toJson(),
        "images": images?.toJson(),
        "videos": videos?.toJson(),
    };
}

/// Bölüm görselleri: episode images ucu yalnızca `stills` döndürür
/// (backdrops/logos/posters yok). Kareler ortak Backdrop sınıfıyla
/// pars edilir.
class TvEpisodeImages {
    final List<Backdrop>? stills;

    TvEpisodeImages({this.stills});

    factory TvEpisodeImages.fromJson(Map<String, dynamic> json) => TvEpisodeImages(
        stills: json["stills"] == null ? [] : List<Backdrop>.from(json["stills"]!.map((x) => Backdrop.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "stills": stills == null ? [] : List<dynamic>.from(stills!.map((x) => x.toJson())),
    };
}
