import 'dart:convert';

import 'movie_detail_model.dart';

// lib/data/models/tv_series_detail_model.dart
// TV dizisi detay modeli. /tv/{series_id} ucu + append_to_response:
// aggregate_credits, credits, episode_groups, external_ids, images,
// keywords, videos, watch/providers.
//
// Ortak sınıflar (Genre, Images, Backdrop, Keywords, ExternalIds,
// ProductionCompany, ProductionCountry, SpokenLanguage, Videos,
// MovieDetailResult, Credits, Cast) movie_detail_model.dart'tan alınır;
// sadece diziye özel sınıflar burada tanımlanır.

class TvSeriesDetailModel {
    final bool? adult;
    final String? backdropPath;
    final List<TvCreatedBy>? createdBy;
    final List<int>? episodeRunTime;
    final DateTime? firstAirDate;
    final List<Genre>? genres;
    final String? homepage;
    final int? id;
    final bool? inProduction;
    final List<String>? languages;
    final DateTime? lastAirDate;
    final TvEpisode? lastEpisodeToAir;
    final String? name;
    final TvEpisode? nextEpisodeToAir;
    final List<TvNetwork>? networks;
    final int? numberOfEpisodes;
    final int? numberOfSeasons;
    final List<String>? originCountry;
    final String? originalLanguage;
    final String? originalName;
    final String? overview;
    final double? popularity;
    final String? posterPath;
    final List<ProductionCompany>? productionCompanies;
    final List<ProductionCountry>? productionCountries;
    final List<TvSeason>? seasons;
    final List<SpokenLanguage>? spokenLanguages;
    final String? status;
    final String? tagline;
    final String? type;
    final double? voteAverage;
    final int? voteCount;
    final TvAggregateCredits? aggregateCredits;
    final Credits? credits;
    final TvEpisodeGroups? episodeGroups;
    final ExternalIds? externalIds;
    final Images? images;
    final Keywords? keywords;
    final Videos? videos;
    final TvWatchProviders? watchProviders;

    TvSeriesDetailModel({
        this.adult,
        this.backdropPath,
        this.createdBy,
        this.episodeRunTime,
        this.firstAirDate,
        this.genres,
        this.homepage,
        this.id,
        this.inProduction,
        this.languages,
        this.lastAirDate,
        this.lastEpisodeToAir,
        this.name,
        this.nextEpisodeToAir,
        this.networks,
        this.numberOfEpisodes,
        this.numberOfSeasons,
        this.originCountry,
        this.originalLanguage,
        this.originalName,
        this.overview,
        this.popularity,
        this.posterPath,
        this.productionCompanies,
        this.productionCountries,
        this.seasons,
        this.spokenLanguages,
        this.status,
        this.tagline,
        this.type,
        this.voteAverage,
        this.voteCount,
        this.aggregateCredits,
        this.credits,
        this.episodeGroups,
        this.externalIds,
        this.images,
        this.keywords,
        this.videos,
        this.watchProviders,
    });

    factory TvSeriesDetailModel.fromRawJson(String str) => TvSeriesDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory TvSeriesDetailModel.fromJson(Map<String, dynamic> json) => TvSeriesDetailModel(
        adult: json["adult"],
        backdropPath: json["backdrop_path"],
        createdBy: json["created_by"] == null ? [] : List<TvCreatedBy>.from(json["created_by"]!.map((x) => TvCreatedBy.fromJson(x))),
        episodeRunTime: json["episode_run_time"] == null ? [] : List<int>.from(json["episode_run_time"]!.map((x) => x)),
        firstAirDate: parseJsonDate(json["first_air_date"]),
        genres: json["genres"] == null ? [] : List<Genre>.from(json["genres"]!.map((x) => Genre.fromJson(x))),
        homepage: json["homepage"],
        id: json["id"],
        inProduction: json["in_production"],
        languages: json["languages"] == null ? [] : List<String>.from(json["languages"]!.map((x) => x)),
        lastAirDate: parseJsonDate(json["last_air_date"]),
        lastEpisodeToAir: json["last_episode_to_air"] is Map ? TvEpisode.fromJson(Map<String, dynamic>.from(json["last_episode_to_air"] as Map)) : null,
        name: json["name"],
        // TMDB'de next_episode_to_air bir nesnedir; bazı kayıtlarda null/boş
        // döndüğü için nesne değilse güvenli şekilde yok sayılır.
        nextEpisodeToAir: json["next_episode_to_air"] is Map ? TvEpisode.fromJson(Map<String, dynamic>.from(json["next_episode_to_air"] as Map)) : null,
        networks: json["networks"] == null ? [] : List<TvNetwork>.from(json["networks"]!.map((x) => TvNetwork.fromJson(x))),
        numberOfEpisodes: json["number_of_episodes"],
        numberOfSeasons: json["number_of_seasons"],
        originCountry: json["origin_country"] == null ? [] : List<String>.from(json["origin_country"]!.map((x) => x)),
        originalLanguage: json["original_language"],
        originalName: json["original_name"],
        overview: json["overview"],
        popularity: json["popularity"]?.toDouble(),
        posterPath: json["poster_path"],
        productionCompanies: json["production_companies"] == null ? [] : List<ProductionCompany>.from(json["production_companies"]!.map((x) => ProductionCompany.fromJson(x))),
        productionCountries: json["production_countries"] == null ? [] : List<ProductionCountry>.from(json["production_countries"]!.map((x) => ProductionCountry.fromJson(x))),
        seasons: json["seasons"] == null ? [] : List<TvSeason>.from(json["seasons"]!.map((x) => TvSeason.fromJson(x))),
        spokenLanguages: json["spoken_languages"] == null ? [] : List<SpokenLanguage>.from(json["spoken_languages"]!.map((x) => SpokenLanguage.fromJson(x))),
        status: json["status"],
        tagline: json["tagline"],
        type: json["type"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        aggregateCredits: json["aggregate_credits"] == null ? null : TvAggregateCredits.fromJson(json["aggregate_credits"]),
        credits: json["credits"] == null ? null : Credits.fromJson(json["credits"]),
        episodeGroups: json["episode_groups"] == null ? null : TvEpisodeGroups.fromJson(json["episode_groups"]),
        externalIds: json["external_ids"] == null ? null : ExternalIds.fromJson(json["external_ids"]),
        images: json["images"] == null ? null : Images.fromJson(json["images"]),
        keywords: json["keywords"] == null ? null : Keywords.fromJson(json["keywords"]),
        videos: json["videos"] == null ? null : Videos.fromJson(json["videos"]),
        watchProviders: json["watch/providers"] == null ? null : TvWatchProviders.fromJson(json["watch/providers"]),
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "backdrop_path": backdropPath,
        "created_by": createdBy == null ? [] : List<dynamic>.from(createdBy!.map((x) => x.toJson())),
        "episode_run_time": episodeRunTime == null ? [] : List<dynamic>.from(episodeRunTime!.map((x) => x)),
        "first_air_date": firstAirDate?.toIso8601String(),
        "genres": genres == null ? [] : List<dynamic>.from(genres!.map((x) => x.toJson())),
        "homepage": homepage,
        "id": id,
        "in_production": inProduction,
        "languages": languages == null ? [] : List<dynamic>.from(languages!.map((x) => x)),
        "last_air_date": lastAirDate?.toIso8601String(),
        "last_episode_to_air": lastEpisodeToAir?.toJson(),
        "name": name,
        "next_episode_to_air": nextEpisodeToAir?.toJson(),
        "networks": networks == null ? [] : List<dynamic>.from(networks!.map((x) => x.toJson())),
        "number_of_episodes": numberOfEpisodes,
        "number_of_seasons": numberOfSeasons,
        "origin_country": originCountry == null ? [] : List<dynamic>.from(originCountry!.map((x) => x)),
        "original_language": originalLanguage,
        "original_name": originalName,
        "overview": overview,
        "popularity": popularity,
        "poster_path": posterPath,
        "production_companies": productionCompanies == null ? [] : List<dynamic>.from(productionCompanies!.map((x) => x.toJson())),
        "production_countries": productionCountries == null ? [] : List<dynamic>.from(productionCountries!.map((x) => x.toJson())),
        "seasons": seasons == null ? [] : List<dynamic>.from(seasons!.map((x) => x.toJson())),
        "spoken_languages": spokenLanguages == null ? [] : List<dynamic>.from(spokenLanguages!.map((x) => x.toJson())),
        "status": status,
        "tagline": tagline,
        "type": type,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "aggregate_credits": aggregateCredits?.toJson(),
        "credits": credits?.toJson(),
        "episode_groups": episodeGroups?.toJson(),
        "external_ids": externalIds?.toJson(),
        "images": images?.toJson(),
        "keywords": keywords?.toJson(),
        "videos": videos?.toJson(),
        "watch/providers": watchProviders?.toJson(),
    };
}

/// Dizinin yaratıcısı (created_by).
class TvCreatedBy {
    final int? id;
    final String? creditId;
    final String? name;
    final int? gender;
    final String? profilePath;

    TvCreatedBy({
        this.id,
        this.creditId,
        this.name,
        this.gender,
        this.profilePath,
    });

    factory TvCreatedBy.fromJson(Map<String, dynamic> json) => TvCreatedBy(
        id: json["id"],
        creditId: json["credit_id"],
        name: json["name"],
        gender: json["gender"],
        profilePath: json["profile_path"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "credit_id": creditId,
        "name": name,
        "gender": gender,
        "profile_path": profilePath,
    };
}

/// Tek bir bölüm (last/next episode to air).
class TvEpisode {
    final int? id;
    final String? name;
    final String? overview;
    final double? voteAverage;
    final int? voteCount;
    final DateTime? airDate;
    final int? episodeNumber;
    final String? productionCode;
    final int? runtime;
    final int? seasonNumber;
    final int? showId;
    final String? stillPath;

    TvEpisode({
        this.id,
        this.name,
        this.overview,
        this.voteAverage,
        this.voteCount,
        this.airDate,
        this.episodeNumber,
        this.productionCode,
        this.runtime,
        this.seasonNumber,
        this.showId,
        this.stillPath,
    });

    factory TvEpisode.fromJson(Map<String, dynamic> json) => TvEpisode(
        id: json["id"],
        name: json["name"],
        overview: json["overview"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        airDate: parseJsonDate(json["air_date"]),
        episodeNumber: json["episode_number"],
        productionCode: json["production_code"],
        runtime: json["runtime"],
        seasonNumber: json["season_number"],
        showId: json["show_id"],
        stillPath: json["still_path"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "overview": overview,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "air_date": airDate?.toIso8601String(),
        "episode_number": episodeNumber,
        "production_code": productionCode,
        "runtime": runtime,
        "season_number": seasonNumber,
        "show_id": showId,
        "still_path": stillPath,
    };
}

/// Yayın ağı (network).
class TvNetwork {
    final int? id;
    final String? logoPath;
    final String? name;
    final String? originCountry;

    TvNetwork({
        this.id,
        this.logoPath,
        this.name,
        this.originCountry,
    });

    factory TvNetwork.fromJson(Map<String, dynamic> json) => TvNetwork(
        id: json["id"],
        logoPath: json["logo_path"],
        name: json["name"],
        originCountry: json["origin_country"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "logo_path": logoPath,
        "name": name,
        "origin_country": originCountry,
    };
}

/// Sezon kartı.
class TvSeason {
    final DateTime? airDate;
    final int? episodeCount;
    final int? id;
    final String? name;
    final String? overview;
    final String? posterPath;
    final int? seasonNumber;
    final double? voteAverage;

    TvSeason({
        this.airDate,
        this.episodeCount,
        this.id,
        this.name,
        this.overview,
        this.posterPath,
        this.seasonNumber,
        this.voteAverage,
    });

    factory TvSeason.fromJson(Map<String, dynamic> json) => TvSeason(
        airDate: parseJsonDate(json["air_date"]),
        episodeCount: json["episode_count"],
        id: json["id"],
        name: json["name"],
        overview: json["overview"],
        posterPath: json["poster_path"],
        seasonNumber: json["season_number"],
        voteAverage: json["vote_average"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "air_date": airDate?.toIso8601String(),
        "episode_count": episodeCount,
        "id": id,
        "name": name,
        "overview": overview,
        "poster_path": posterPath,
        "season_number": seasonNumber,
        "vote_average": voteAverage,
    };
}

/// Toplu kadro (aggregate_credits): roller/job'lar bölüm sayılarıyla gelir.
class TvAggregateCredits {
    final List<TvAggregateCast>? cast;
    final List<TvAggregateCrew>? crew;

    TvAggregateCredits({this.cast, this.crew});

    factory TvAggregateCredits.fromJson(Map<String, dynamic> json) => TvAggregateCredits(
        cast: json["cast"] == null ? [] : List<TvAggregateCast>.from(json["cast"]!.map((x) => TvAggregateCast.fromJson(x))),
        crew: json["crew"] == null ? [] : List<TvAggregateCrew>.from(json["crew"]!.map((x) => TvAggregateCrew.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "cast": cast == null ? [] : List<dynamic>.from(cast!.map((x) => x.toJson())),
        "crew": crew == null ? [] : List<dynamic>.from(crew!.map((x) => x.toJson())),
    };
}

class TvAggregateCast {
    final bool? adult;
    final int? gender;
    final int? id;
    final String? knownForDepartment;
    final String? name;
    final String? originalName;
    final double? popularity;
    final String? profilePath;
    final List<TvRole>? roles;
    final int? order;
    final int? totalEpisodeCount;

    TvAggregateCast({
        this.adult,
        this.gender,
        this.id,
        this.knownForDepartment,
        this.name,
        this.originalName,
        this.popularity,
        this.profilePath,
        this.roles,
        this.order,
        this.totalEpisodeCount,
    });

    factory TvAggregateCast.fromJson(Map<String, dynamic> json) => TvAggregateCast(
        adult: json["adult"],
        gender: json["gender"],
        id: json["id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        originalName: json["original_name"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
        roles: json["roles"] == null ? [] : List<TvRole>.from(json["roles"]!.map((x) => TvRole.fromJson(x))),
        order: json["order"],
        totalEpisodeCount: json["total_episode_count"],
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "gender": gender,
        "id": id,
        "known_for_department": knownForDepartment,
        "name": name,
        "original_name": originalName,
        "popularity": popularity,
        "profile_path": profilePath,
        "roles": roles == null ? [] : List<dynamic>.from(roles!.map((x) => x.toJson())),
        "order": order,
        "total_episode_count": totalEpisodeCount,
    };
}

/// Bir oyuncunun dizideki rolü (karakter + bölüm sayısı).
class TvRole {
    final String? creditId;
    final String? character;
    final int? episodeCount;
    final int? totalEpisodeCount;
    final int? order;

    TvRole({
        this.creditId,
        this.character,
        this.episodeCount,
        this.totalEpisodeCount,
        this.order,
    });

    factory TvRole.fromJson(Map<String, dynamic> json) => TvRole(
        creditId: json["credit_id"],
        character: json["character"],
        episodeCount: json["episode_count"],
        totalEpisodeCount: json["total_episode_count"],
        order: json["order"],
    );

    Map<String, dynamic> toJson() => {
        "credit_id": creditId,
        "character": character,
        "episode_count": episodeCount,
        "total_episode_count": totalEpisodeCount,
        "order": order,
    };
}

class TvAggregateCrew {
    final bool? adult;
    final int? gender;
    final int? id;
    final String? knownForDepartment;
    final String? name;
    final String? originalName;
    final double? popularity;
    final String? profilePath;
    final String? department;
    final List<TvJob>? jobs;
    final int? totalEpisodeCount;

    TvAggregateCrew({
        this.adult,
        this.gender,
        this.id,
        this.knownForDepartment,
        this.name,
        this.originalName,
        this.popularity,
        this.profilePath,
        this.department,
        this.jobs,
        this.totalEpisodeCount,
    });

    factory TvAggregateCrew.fromJson(Map<String, dynamic> json) => TvAggregateCrew(
        adult: json["adult"],
        gender: json["gender"],
        id: json["id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        originalName: json["original_name"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
        department: json["department"],
        jobs: json["jobs"] == null ? [] : List<TvJob>.from(json["jobs"]!.map((x) => TvJob.fromJson(x))),
        totalEpisodeCount: json["total_episode_count"],
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "gender": gender,
        "id": id,
        "known_for_department": knownForDepartment,
        "name": name,
        "original_name": originalName,
        "popularity": popularity,
        "profile_path": profilePath,
        "department": department,
        "jobs": jobs == null ? [] : List<dynamic>.from(jobs!.map((x) => x.toJson())),
        "total_episode_count": totalEpisodeCount,
    };
}

/// Ekip üyesinin dizideki görevi (job + bölüm sayısı).
class TvJob {
    final String? creditId;
    final String? job;
    final int? episodeCount;
    final String? department;
    final int? totalEpisodeCount;

    TvJob({
        this.creditId,
        this.job,
        this.episodeCount,
        this.department,
        this.totalEpisodeCount,
    });

    factory TvJob.fromJson(Map<String, dynamic> json) => TvJob(
        creditId: json["credit_id"],
        job: json["job"],
        episodeCount: json["episode_count"],
        department: json["department"],
        totalEpisodeCount: json["total_episode_count"],
    );

    Map<String, dynamic> toJson() => {
        "credit_id": creditId,
        "job": job,
        "episode_count": episodeCount,
        "department": department,
        "total_episode_count": totalEpisodeCount,
    };
}

/// Bölüm grupları (episode_groups).
class TvEpisodeGroups {
    final List<TvEpisodeGroupSummary>? results;

    TvEpisodeGroups({this.results});

    factory TvEpisodeGroups.fromJson(Map<String, dynamic> json) => TvEpisodeGroups(
        results: json["results"] == null ? [] : List<TvEpisodeGroupSummary>.from(json["results"]!.map((x) => TvEpisodeGroupSummary.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "results": results == null ? [] : List<dynamic>.from(results!.map((x) => x.toJson())),
    };
}

class TvEpisodeGroupSummary {
    final String? description;
    final int? episodeCount;
    final int? groupCount;
    final String? id;
    final String? name;
    final TvEpisodeGroupNetwork? network;

    TvEpisodeGroupSummary({
        this.description,
        this.episodeCount,
        this.groupCount,
        this.id,
        this.name,
        this.network,
    });

    factory TvEpisodeGroupSummary.fromJson(Map<String, dynamic> json) => TvEpisodeGroupSummary(
        description: json["description"],
        episodeCount: json["episode_count"],
        groupCount: json["group_count"],
        id: json["id"]?.toString(),
        name: json["name"],
        network: json["network"] == null ? null : TvEpisodeGroupNetwork.fromJson(json["network"]),
    );

    Map<String, dynamic> toJson() => {
        "description": description,
        "episode_count": episodeCount,
        "group_count": groupCount,
        "id": id,
        "name": name,
        "network": network?.toJson(),
    };
}

class TvEpisodeGroupNetwork {
    final int? type;
    final int? id;

    TvEpisodeGroupNetwork({this.type, this.id});

    factory TvEpisodeGroupNetwork.fromJson(Map<String, dynamic> json) => TvEpisodeGroupNetwork(
        type: json["type"],
        id: json["id"],
    );

    Map<String, dynamic> toJson() => {"type": type, "id": id};
}

/// İzleme sağlayıcıları (watch/providers): ülke kodu -> sağlayıcılar.
class TvWatchProviders {
    final int? id;
    final Map<String, TvProviderCountry>? results;

    TvWatchProviders({this.id, this.results});

    factory TvWatchProviders.fromJson(Map<String, dynamic> json) => TvWatchProviders(
        id: json["id"],
        results: json["results"] == null
            ? null
            : Map<String, TvProviderCountry>.from(
                (json["results"] as Map).map((k, v) => MapEntry(
                    k.toString(),
                    v is Map ? TvProviderCountry.fromJson(Map<String, dynamic>.from(v)) : TvProviderCountry(),
                  )),
              ),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "results": results?.map((k, v) => MapEntry(k, v.toJson())),
    };
}

class TvProviderCountry {
    final String? link;
    final List<TvProvider>? flatrate;
    final List<TvProvider>? rent;
    final List<TvProvider>? buy;

    TvProviderCountry({this.link, this.flatrate, this.rent, this.buy});

    factory TvProviderCountry.fromJson(Map<String, dynamic> json) => TvProviderCountry(
        link: json["link"],
        flatrate: json["flatrate"] == null ? [] : List<TvProvider>.from(json["flatrate"]!.map((x) => TvProvider.fromJson(x))),
        rent: json["rent"] == null ? [] : List<TvProvider>.from(json["rent"]!.map((x) => TvProvider.fromJson(x))),
        buy: json["buy"] == null ? [] : List<TvProvider>.from(json["buy"]!.map((x) => TvProvider.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "link": link,
        "flatrate": flatrate == null ? [] : List<dynamic>.from(flatrate!.map((x) => x.toJson())),
        "rent": rent == null ? [] : List<dynamic>.from(rent!.map((x) => x.toJson())),
        "buy": buy == null ? [] : List<dynamic>.from(buy!.map((x) => x.toJson())),
    };
}

class TvProvider {
    final String? logoPath;
    final int? providerId;
    final String? providerName;
    final int? displayPriority;

    TvProvider({
        this.logoPath,
        this.providerId,
        this.providerName,
        this.displayPriority,
    });

    factory TvProvider.fromJson(Map<String, dynamic> json) => TvProvider(
        logoPath: json["logo_path"],
        providerId: json["provider_id"],
        providerName: json["provider_name"],
        displayPriority: json["display_priority"],
    );

    Map<String, dynamic> toJson() => {
        "logo_path": logoPath,
        "provider_id": providerId,
        "provider_name": providerName,
        "display_priority": displayPriority,
    };
}
