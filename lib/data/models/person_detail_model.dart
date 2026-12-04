import 'dart:convert';

class PersonDetailModel {
    final bool? adult;
    final List<String>? alsoKnownAs;
    final String? biography;
    final DateTime? birthday;
    final String? deathday;
    final int? gender;
    final String? homepage;
    final int? id;
    final String? imdbId;
    final String? knownForDepartment;
    final String? name;
    final String? placeOfBirth;
    final double? popularity;
    final String? profilePath;
    final CombinedCredits? combinedCredits;
    final ExternalIds? externalIds;
    final Images? images;

    PersonDetailModel({
        this.adult,
        this.alsoKnownAs,
        this.biography,
        this.birthday,
        this.deathday,
        this.gender,
        this.homepage,
        this.id,
        this.imdbId,
        this.knownForDepartment,
        this.name,
        this.placeOfBirth,
        this.popularity,
        this.profilePath,
        this.combinedCredits,
        this.externalIds,
        this.images,
    });

    PersonDetailModel copyWith({
        bool? adult,
        List<String>? alsoKnownAs,
        String? biography,
        DateTime? birthday,
        String? deathday,
        int? gender,
        String? homepage,
        int? id,
        String? imdbId,
        String? knownForDepartment,
        String? name,
        String? placeOfBirth,
        double? popularity,
        String? profilePath,
        CombinedCredits? combinedCredits,
        ExternalIds? externalIds,
        Images? images,
    }) => 
        PersonDetailModel(
            adult: adult ?? this.adult,
            alsoKnownAs: alsoKnownAs ?? this.alsoKnownAs,
            biography: biography ?? this.biography,
            birthday: birthday ?? this.birthday,
            deathday: deathday ?? this.deathday,
            gender: gender ?? this.gender,
            homepage: homepage ?? this.homepage,
            id: id ?? this.id,
            imdbId: imdbId ?? this.imdbId,
            knownForDepartment: knownForDepartment ?? this.knownForDepartment,
            name: name ?? this.name,
            placeOfBirth: placeOfBirth ?? this.placeOfBirth,
            popularity: popularity ?? this.popularity,
            profilePath: profilePath ?? this.profilePath,
            combinedCredits: combinedCredits ?? this.combinedCredits,
            externalIds: externalIds ?? this.externalIds,
            images: images ?? this.images,
        );

    factory PersonDetailModel.fromRawJson(String str) => PersonDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory PersonDetailModel.fromJson(Map<String, dynamic> json) => PersonDetailModel(
        adult: json["adult"],
        alsoKnownAs: json["also_known_as"] == null ? [] : List<String>.from(json["also_known_as"]!.map((x) => x)),
        biography: json["biography"],
        birthday: json["birthday"] == null ? null : DateTime.parse(json["birthday"]),
        deathday: json["deathday"],
        gender: json["gender"],
        homepage: json["homepage"],
        id: json["id"],
        imdbId: json["imdb_id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        placeOfBirth: json["place_of_birth"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
        combinedCredits: json["combined_credits"] == null ? null : CombinedCredits.fromJson(json["combined_credits"]),
        externalIds: json["external_ids"] == null ? null : ExternalIds.fromJson(json["external_ids"]),
        images: json["images"] == null ? null : Images.fromJson(json["images"]),
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "also_known_as": alsoKnownAs == null ? [] : List<dynamic>.from(alsoKnownAs!.map((x) => x)),
        "biography": biography,
        "birthday": birthday == null ? null : "${birthday!.year.toString().padLeft(4, '0')}-${birthday!.month.toString().padLeft(2, '0')}-${birthday!.day.toString().padLeft(2, '0')}",
        "deathday": deathday,
        "gender": gender,
        "homepage": homepage,
        "id": id,
        "imdb_id": imdbId,
        "known_for_department": knownForDepartment,
        "name": name,
        "place_of_birth": placeOfBirth,
        "popularity": popularity,
        "profile_path": profilePath,
        "combined_credits": combinedCredits?.toJson(),
        "external_ids": externalIds?.toJson(),
        "images": images?.toJson(),
    };
}

class CombinedCredits {
    final List<Cast>? cast;
    final List<Cast>? crew;

    CombinedCredits({
        this.cast,
        this.crew,
    });

    CombinedCredits copyWith({
        List<Cast>? cast,
        List<Cast>? crew,
    }) => 
        CombinedCredits(
            cast: cast ?? this.cast,
            crew: crew ?? this.crew,
        );

    factory CombinedCredits.fromRawJson(String str) => CombinedCredits.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory CombinedCredits.fromJson(Map<String, dynamic> json) => CombinedCredits(
        cast: json["cast"] == null ? [] : List<Cast>.from(json["cast"]!.map((x) => Cast.fromJson(x))),
        crew: json["crew"] == null ? [] : List<Cast>.from(json["crew"]!.map((x) => Cast.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "cast": cast == null ? [] : List<dynamic>.from(cast!.map((x) => x.toJson())),
        "crew": crew == null ? [] : List<dynamic>.from(crew!.map((x) => x.toJson())),
    };
}

class Cast {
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
    final String? releaseDate;
    final bool? softcore;
    final bool? video;
    final double? voteAverage;
    final int? voteCount;
    final String? character;
    final String? creditId;
    final int? order;
    final String? mediaType;
    final List<String>? originCountry;
    final String? originalName;
    final String? firstAirDate;
    final String? name;
    final int? episodeCount;
    final DateTime? firstCreditAirDate;
    final String? department;
    final String? job;

    Cast({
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
        this.character,
        this.creditId,
        this.order,
        this.mediaType,
        this.originCountry,
        this.originalName,
        this.firstAirDate,
        this.name,
        this.episodeCount,
        this.firstCreditAirDate,
        this.department,
        this.job,
    });

    Cast copyWith({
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
        String? releaseDate,
        bool? softcore,
        bool? video,
        double? voteAverage,
        int? voteCount,
        String? character,
        String? creditId,
        int? order,
        String? mediaType,
        List<String>? originCountry,
        String? originalName,
        String? firstAirDate,
        String? name,
        int? episodeCount,
        DateTime? firstCreditAirDate,
        String? department,
        String? job,
    }) => 
        Cast(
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
            character: character ?? this.character,
            creditId: creditId ?? this.creditId,
            order: order ?? this.order,
            mediaType: mediaType ?? this.mediaType,
            originCountry: originCountry ?? this.originCountry,
            originalName: originalName ?? this.originalName,
            firstAirDate: firstAirDate ?? this.firstAirDate,
            name: name ?? this.name,
            episodeCount: episodeCount ?? this.episodeCount,
            firstCreditAirDate: firstCreditAirDate ?? this.firstCreditAirDate,
            department: department ?? this.department,
            job: job ?? this.job,
        );

    factory Cast.fromRawJson(String str) => Cast.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Cast.fromJson(Map<String, dynamic> json) => Cast(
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
        releaseDate: json["release_date"],
        softcore: json["softcore"],
        video: json["video"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        character: json["character"],
        creditId: json["credit_id"],
        order: json["order"],
        mediaType: json["media_type"],
        originCountry: json["origin_country"] == null ? [] : List<String>.from(json["origin_country"]!.map((x) => x)),
        originalName: json["original_name"],
        firstAirDate: json["first_air_date"],
        name: json["name"],
        episodeCount: json["episode_count"],
        firstCreditAirDate: json["first_credit_air_date"] == null ? null : DateTime.parse(json["first_credit_air_date"]),
        department: json["department"],
        job: json["job"],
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
        "release_date": releaseDate,
        "softcore": softcore,
        "video": video,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "character": character,
        "credit_id": creditId,
        "order": order,
        "media_type": mediaType,
        "origin_country": originCountry == null ? [] : List<dynamic>.from(originCountry!.map((x) => x)),
        "original_name": originalName,
        "first_air_date": firstAirDate,
        "name": name,
        "episode_count": episodeCount,
        "first_credit_air_date": firstCreditAirDate == null ? null : "${firstCreditAirDate!.year.toString().padLeft(4, '0')}-${firstCreditAirDate!.month.toString().padLeft(2, '0')}-${firstCreditAirDate!.day.toString().padLeft(2, '0')}",
        "department": department,
        "job": job,
    };
}

class ExternalIds {
    final String? freebaseMid;
    final String? freebaseId;
    final String? imdbId;
    final int? tvrageId;
    final String? wikidataId;
    final String? facebookId;
    final String? instagramId;
    final String? tiktokId;
    final String? twitterId;
    final String? youtubeId;

    ExternalIds({
        this.freebaseMid,
        this.freebaseId,
        this.imdbId,
        this.tvrageId,
        this.wikidataId,
        this.facebookId,
        this.instagramId,
        this.tiktokId,
        this.twitterId,
        this.youtubeId,
    });

    ExternalIds copyWith({
        String? freebaseMid,
        String? freebaseId,
        String? imdbId,
        int? tvrageId,
        String? wikidataId,
        String? facebookId,
        String? instagramId,
        String? tiktokId,
        String? twitterId,
        String? youtubeId,
    }) => 
        ExternalIds(
            freebaseMid: freebaseMid ?? this.freebaseMid,
            freebaseId: freebaseId ?? this.freebaseId,
            imdbId: imdbId ?? this.imdbId,
            tvrageId: tvrageId ?? this.tvrageId,
            wikidataId: wikidataId ?? this.wikidataId,
            facebookId: facebookId ?? this.facebookId,
            instagramId: instagramId ?? this.instagramId,
            tiktokId: tiktokId ?? this.tiktokId,
            twitterId: twitterId ?? this.twitterId,
            youtubeId: youtubeId ?? this.youtubeId,
        );

    factory ExternalIds.fromRawJson(String str) => ExternalIds.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ExternalIds.fromJson(Map<String, dynamic> json) => ExternalIds(
        freebaseMid: json["freebase_mid"],
        freebaseId: json["freebase_id"],
        imdbId: json["imdb_id"],
        tvrageId: json["tvrage_id"],
        wikidataId: json["wikidata_id"],
        facebookId: json["facebook_id"],
        instagramId: json["instagram_id"],
        tiktokId: json["tiktok_id"],
        twitterId: json["twitter_id"],
        youtubeId: json["youtube_id"],
    );

    Map<String, dynamic> toJson() => {
        "freebase_mid": freebaseMid,
        "freebase_id": freebaseId,
        "imdb_id": imdbId,
        "tvrage_id": tvrageId,
        "wikidata_id": wikidataId,
        "facebook_id": facebookId,
        "instagram_id": instagramId,
        "tiktok_id": tiktokId,
        "twitter_id": twitterId,
        "youtube_id": youtubeId,
    };
}

class Images {
    final List<Profile>? profiles;

    Images({
        this.profiles,
    });

    Images copyWith({
        List<Profile>? profiles,
    }) => 
        Images(
            profiles: profiles ?? this.profiles,
        );

    factory Images.fromRawJson(String str) => Images.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Images.fromJson(Map<String, dynamic> json) => Images(
        profiles: json["profiles"] == null ? [] : List<Profile>.from(json["profiles"]!.map((x) => Profile.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "profiles": profiles == null ? [] : List<dynamic>.from(profiles!.map((x) => x.toJson())),
    };
}

class Profile {
    final double? aspectRatio;
    final int? height;
    final String? iso31661;
    final String? iso6391;
    final String? filePath;
    final double? voteAverage;
    final int? voteCount;
    final int? width;

    Profile({
        this.aspectRatio,
        this.height,
        this.iso31661,
        this.iso6391,
        this.filePath,
        this.voteAverage,
        this.voteCount,
        this.width,
    });

    Profile copyWith({
        double? aspectRatio,
        int? height,
        String? iso31661,
        String? iso6391,
        String? filePath,
        double? voteAverage,
        int? voteCount,
        int? width,
    }) => 
        Profile(
            aspectRatio: aspectRatio ?? this.aspectRatio,
            height: height ?? this.height,
            iso31661: iso31661 ?? this.iso31661,
            iso6391: iso6391 ?? this.iso6391,
            filePath: filePath ?? this.filePath,
            voteAverage: voteAverage ?? this.voteAverage,
            voteCount: voteCount ?? this.voteCount,
            width: width ?? this.width,
        );

    factory Profile.fromRawJson(String str) => Profile.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        aspectRatio: json["aspect_ratio"]?.toDouble(),
        height: json["height"],
        iso31661: json["iso_3166_1"],
        iso6391: json["iso_639_1"],
        filePath: json["file_path"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        width: json["width"],
    );

    Map<String, dynamic> toJson() => {
        "aspect_ratio": aspectRatio,
        "height": height,
        "iso_3166_1": iso31661,
        "iso_639_1": iso6391,
        "file_path": filePath,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "width": width,
    };
}
