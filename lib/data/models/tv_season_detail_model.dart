import 'dart:convert';

import 'movie_detail_model.dart';
import 'tv_series_detail_model.dart';

// lib/data/models/tv_season_detail_model.dart
// TV sezonu detay modeli. /tv/{series_id}/season/{season_number} ucu +
// append_to_response: aggregate_credits, credits, external_ids, images,
// videos, watch/providers.
//
// Ortak sınıflar (Credits, Cast, ExternalIds, Images, Videos,
// MovieDetailResult) movie_detail_model.dart'tan; TvAggregateCredits,
// TvAggregateCast, TvAggregateCrew, TvNetwork, TvWatchProviders,
// TvProviderCountry, TvProvider tv_series_detail_model.dart'tan alınır.
// Sadece sezona özel sınıflar burada tanımlanır.

class TvSeasonDetailModel {
    final String? underscoreId; // _id
    final DateTime? airDate;
    final List<TvSeasonEpisode>? episodes;
    final String? name;
    final List<TvNetwork>? networks;
    final String? overview;
    final int? id;
    final String? posterPath;
    final int? seasonNumber;
    final double? voteAverage;
    final List<TvSeasonCrewMember>? crew;
    final TvAggregateCredits? aggregateCredits;
    final Credits? credits;
    final ExternalIds? externalIds;
    final Images? images;
    final Videos? videos;
    final TvWatchProviders? watchProviders;

    TvSeasonDetailModel({
        this.underscoreId,
        this.airDate,
        this.episodes,
        this.name,
        this.networks,
        this.overview,
        this.id,
        this.posterPath,
        this.seasonNumber,
        this.voteAverage,
        this.crew,
        this.aggregateCredits,
        this.credits,
        this.externalIds,
        this.images,
        this.videos,
        this.watchProviders,
    });

    factory TvSeasonDetailModel.fromRawJson(String str) => TvSeasonDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory TvSeasonDetailModel.fromJson(Map<String, dynamic> json) => TvSeasonDetailModel(
        underscoreId: json["_id"]?.toString(),
        airDate: parseJsonDate(json["air_date"]),
        episodes: json["episodes"] == null ? [] : List<TvSeasonEpisode>.from(json["episodes"]!.map((x) => TvSeasonEpisode.fromJson(x))),
        name: json["name"],
        networks: json["networks"] == null ? [] : List<TvNetwork>.from(json["networks"]!.map((x) => TvNetwork.fromJson(x))),
        overview: json["overview"],
        id: json["id"],
        posterPath: json["poster_path"],
        seasonNumber: json["season_number"],
        voteAverage: json["vote_average"]?.toDouble(),
        crew: json["crew"] == null ? [] : List<TvSeasonCrewMember>.from(json["crew"]!.map((x) => TvSeasonCrewMember.fromJson(x))),
        aggregateCredits: json["aggregate_credits"] == null ? null : TvAggregateCredits.fromJson(json["aggregate_credits"]),
        credits: json["credits"] == null ? null : Credits.fromJson(json["credits"]),
        externalIds: json["external_ids"] == null ? null : ExternalIds.fromJson(json["external_ids"]),
        images: json["images"] == null ? null : Images.fromJson(json["images"]),
        videos: json["videos"] == null ? null : Videos.fromJson(json["videos"]),
        watchProviders: json["watch/providers"] == null ? null : TvWatchProviders.fromJson(json["watch/providers"]),
    );

    Map<String, dynamic> toJson() => {
        "_id": underscoreId,
        "air_date": airDate?.toIso8601String(),
        "episodes": episodes == null ? [] : List<dynamic>.from(episodes!.map((x) => x.toJson())),
        "name": name,
        "networks": networks == null ? [] : List<dynamic>.from(networks!.map((x) => x.toJson())),
        "overview": overview,
        "id": id,
        "poster_path": posterPath,
        "season_number": seasonNumber,
        "vote_average": voteAverage,
        "crew": crew == null ? [] : List<dynamic>.from(crew!.map((x) => x.toJson())),
        "aggregate_credits": aggregateCredits?.toJson(),
        "credits": credits?.toJson(),
        "external_ids": externalIds?.toJson(),
        "images": images?.toJson(),
        "videos": videos?.toJson(),
        "watch/providers": watchProviders?.toJson(),
    };
}

/// Sezona ait tek bir bölüm (episodes[]).
class TvSeasonEpisode {
    final DateTime? airDate;
    final int? episodeNumber;
    final String? episodeType;
    final int? id;
    final String? name;
    final String? overview;
    final String? productionCode;
    final int? runtime;
    final int? seasonNumber;
    final int? showId;
    final String? stillPath;
    final double? voteAverage;
    final int? voteCount;
    final List<TvSeasonCrewMember>? crew;
    final List<TvSeasonGuestStar>? guestStars;

    TvSeasonEpisode({
        this.airDate,
        this.episodeNumber,
        this.episodeType,
        this.id,
        this.name,
        this.overview,
        this.productionCode,
        this.runtime,
        this.seasonNumber,
        this.showId,
        this.stillPath,
        this.voteAverage,
        this.voteCount,
        this.crew,
        this.guestStars,
    });

    factory TvSeasonEpisode.fromJson(Map<String, dynamic> json) => TvSeasonEpisode(
        airDate: parseJsonDate(json["air_date"]),
        episodeNumber: json["episode_number"],
        episodeType: json["episode_type"],
        id: json["id"],
        name: json["name"],
        overview: json["overview"],
        productionCode: json["production_code"],
        runtime: json["runtime"],
        seasonNumber: json["season_number"],
        showId: json["show_id"],
        stillPath: json["still_path"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        crew: json["crew"] == null ? [] : List<TvSeasonCrewMember>.from(json["crew"]!.map((x) => TvSeasonCrewMember.fromJson(x))),
        guestStars: json["guest_stars"] == null ? [] : List<TvSeasonGuestStar>.from(json["guest_stars"]!.map((x) => TvSeasonGuestStar.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "air_date": airDate?.toIso8601String(),
        "episode_number": episodeNumber,
        "episode_type": episodeType,
        "id": id,
        "name": name,
        "overview": overview,
        "production_code": productionCode,
        "runtime": runtime,
        "season_number": seasonNumber,
        "show_id": showId,
        "still_path": stillPath,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "crew": crew == null ? [] : List<dynamic>.from(crew!.map((x) => x.toJson())),
        "guest_stars": guestStars == null ? [] : List<dynamic>.from(guestStars!.map((x) => x.toJson())),
    };
}

/// Sezon/bölüm ekibi (crew): departman + görev bazlı kişi.
class TvSeasonCrewMember {
    final String? department;
    final String? job;
    final String? creditId;
    final bool? adult;
    final int? gender;
    final int? id;
    final String? knownForDepartment;
    final String? name;
    final String? originalName;
    final double? popularity;
    final String? profilePath;

    TvSeasonCrewMember({
        this.department,
        this.job,
        this.creditId,
        this.adult,
        this.gender,
        this.id,
        this.knownForDepartment,
        this.name,
        this.originalName,
        this.popularity,
        this.profilePath,
    });

    factory TvSeasonCrewMember.fromJson(Map<String, dynamic> json) => TvSeasonCrewMember(
        department: json["department"],
        job: json["job"],
        creditId: json["credit_id"],
        adult: json["adult"],
        gender: json["gender"],
        id: json["id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        originalName: json["original_name"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
    );

    Map<String, dynamic> toJson() => {
        "department": department,
        "job": job,
        "credit_id": creditId,
        "adult": adult,
        "gender": gender,
        "id": id,
        "known_for_department": knownForDepartment,
        "name": name,
        "original_name": originalName,
        "popularity": popularity,
        "profile_path": profilePath,
    };
}

/// Bölüme konuk olan oyuncu (guest_stars[]).
class TvSeasonGuestStar {
    final String? character;
    final String? creditId;
    final int? order;
    final bool? adult;
    final int? gender;
    final int? id;
    final String? knownForDepartment;
    final String? name;
    final String? originalName;
    final double? popularity;
    final String? profilePath;

    TvSeasonGuestStar({
        this.character,
        this.creditId,
        this.order,
        this.adult,
        this.gender,
        this.id,
        this.knownForDepartment,
        this.name,
        this.originalName,
        this.popularity,
        this.profilePath,
    });

    factory TvSeasonGuestStar.fromJson(Map<String, dynamic> json) => TvSeasonGuestStar(
        character: json["character"],
        creditId: json["credit_id"],
        order: json["order"],
        adult: json["adult"],
        gender: json["gender"],
        id: json["id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        originalName: json["original_name"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
    );

    Map<String, dynamic> toJson() => {
        "character": character,
        "credit_id": creditId,
        "order": order,
        "adult": adult,
        "gender": gender,
        "id": id,
        "known_for_department": knownForDepartment,
        "name": name,
        "original_name": originalName,
        "popularity": popularity,
        "profile_path": profilePath,
    };
}
