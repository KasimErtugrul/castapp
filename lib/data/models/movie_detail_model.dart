import 'dart:convert';

/// Güvenli tarih ayrıştırma: null / boş string / bozuk formatta patlamak
/// yerine null döner (TMDB bazı kayıtlarda "" döndürüyor).
DateTime? parseJsonDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is! String) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed);
}

class MovieDetailModel {
    final bool? adult;
    final String? backdropPath;
    final BelongsToCollection? belongsToCollection;
    final int? budget;
    final List<Genre>? genres;
    final String? homepage;
    final int? id;
    final String? imdbId;
    final List<String>? originCountry;
    final String? originalLanguage;
    final String? originalTitle;
    final String? overview;
    final double? popularity;
    final String? posterPath;
    final List<ProductionCompany>? productionCompanies;
    final List<ProductionCountry>? productionCountries;
    final DateTime? releaseDate;
    final int? revenue;
    final int? runtime;
    final bool? softcore;
    final List<SpokenLanguage>? spokenLanguages;
    final String? status;
    final String? tagline;
    final String? title;
    final bool? video;
    final double? voteAverage;
    final int? voteCount;
    final Credits? credits;
    final ExternalIds? externalIds;
    final Images? images;
    final Keywords? keywords;
    final ReleaseDates? releaseDates;
    final Videos? videos;

    MovieDetailModel({
        this.adult,
        this.backdropPath,
        this.belongsToCollection,
        this.budget,
        this.genres,
        this.homepage,
        this.id,
        this.imdbId,
        this.originCountry,
        this.originalLanguage,
        this.originalTitle,
        this.overview,
        this.popularity,
        this.posterPath,
        this.productionCompanies,
        this.productionCountries,
        this.releaseDate,
        this.revenue,
        this.runtime,
        this.softcore,
        this.spokenLanguages,
        this.status,
        this.tagline,
        this.title,
        this.video,
        this.voteAverage,
        this.voteCount,
        this.credits,
        this.externalIds,
        this.images,
        this.keywords,
        this.releaseDates,
        this.videos,
    });

    MovieDetailModel copyWith({
        bool? adult,
        String? backdropPath,
        BelongsToCollection? belongsToCollection,
        int? budget,
        List<Genre>? genres,
        String? homepage,
        int? id,
        String? imdbId,
        List<String>? originCountry,
        String? originalLanguage,
        String? originalTitle,
        String? overview,
        double? popularity,
        String? posterPath,
        List<ProductionCompany>? productionCompanies,
        List<ProductionCountry>? productionCountries,
        DateTime? releaseDate,
        int? revenue,
        int? runtime,
        bool? softcore,
        List<SpokenLanguage>? spokenLanguages,
        String? status,
        String? tagline,
        String? title,
        bool? video,
        double? voteAverage,
        int? voteCount,
        Credits? credits,
        ExternalIds? externalIds,
        Images? images,
        Keywords? keywords,
        ReleaseDates? releaseDates,
        Videos? videos,
    }) =>
        MovieDetailModel(
            adult: adult ?? this.adult,
            backdropPath: backdropPath ?? this.backdropPath,
            belongsToCollection: belongsToCollection ?? this.belongsToCollection,
            budget: budget ?? this.budget,
            genres: genres ?? this.genres,
            homepage: homepage ?? this.homepage,
            id: id ?? this.id,
            imdbId: imdbId ?? this.imdbId,
            originCountry: originCountry ?? this.originCountry,
            originalLanguage: originalLanguage ?? this.originalLanguage,
            originalTitle: originalTitle ?? this.originalTitle,
            overview: overview ?? this.overview,
            popularity: popularity ?? this.popularity,
            posterPath: posterPath ?? this.posterPath,
            productionCompanies: productionCompanies ?? this.productionCompanies,
            productionCountries: productionCountries ?? this.productionCountries,
            releaseDate: releaseDate ?? this.releaseDate,
            revenue: revenue ?? this.revenue,
            runtime: runtime ?? this.runtime,
            softcore: softcore ?? this.softcore,
            spokenLanguages: spokenLanguages ?? this.spokenLanguages,
            status: status ?? this.status,
            tagline: tagline ?? this.tagline,
            title: title ?? this.title,
            video: video ?? this.video,
            voteAverage: voteAverage ?? this.voteAverage,
            voteCount: voteCount ?? this.voteCount,
            credits: credits ?? this.credits,
            externalIds: externalIds ?? this.externalIds,
            images: images ?? this.images,
            keywords: keywords ?? this.keywords,
            releaseDates: releaseDates ?? this.releaseDates,
            videos: videos ?? this.videos,
        );

    factory MovieDetailModel.fromRawJson(String str) => MovieDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieDetailModel.fromJson(Map<String, dynamic> json) => MovieDetailModel(
        adult: json["adult"],
        backdropPath: json["backdrop_path"],
        belongsToCollection: json["belongs_to_collection"] == null ? null : BelongsToCollection.fromJson(json["belongs_to_collection"]),
        budget: json["budget"],
        genres: json["genres"] == null ? [] : List<Genre>.from(json["genres"]!.map((x) => Genre.fromJson(x))),
        homepage: json["homepage"],
        id: json["id"],
        imdbId: json["imdb_id"],
        originCountry: json["origin_country"] == null ? [] : List<String>.from(json["origin_country"]!.map((x) => x)),
        originalLanguage: json["original_language"],
        originalTitle: json["original_title"],
        overview: json["overview"],
        popularity: json["popularity"]?.toDouble(),
        posterPath: json["poster_path"],
        productionCompanies: json["production_companies"] == null ? [] : List<ProductionCompany>.from(json["production_companies"]!.map((x) => ProductionCompany.fromJson(x))),
        productionCountries: json["production_countries"] == null ? [] : List<ProductionCountry>.from(json["production_countries"]!.map((x) => ProductionCountry.fromJson(x))),
        releaseDate: parseJsonDate(json["release_date"]),
        revenue: json["revenue"],
        runtime: json["runtime"],
        softcore: json["softcore"],
        spokenLanguages: json["spoken_languages"] == null ? [] : List<SpokenLanguage>.from(json["spoken_languages"]!.map((x) => SpokenLanguage.fromJson(x))),
        status: json["status"],
        tagline: json["tagline"],
        title: json["title"],
        video: json["video"],
        voteAverage: json["vote_average"]?.toDouble(),
        voteCount: json["vote_count"],
        credits: json["credits"] == null ? null : Credits.fromJson(json["credits"]),
        externalIds: json["external_ids"] == null ? null : ExternalIds.fromJson(json["external_ids"]),
        images: json["images"] == null ? null : Images.fromJson(json["images"]),
        keywords: json["keywords"] == null ? null : Keywords.fromJson(json["keywords"]),
        releaseDates: json["release_dates"] == null ? null : ReleaseDates.fromJson(json["release_dates"]),
        videos: json["videos"] == null ? null : Videos.fromJson(json["videos"]),
    );

    Map<String, dynamic> toJson() => {
        "adult": adult,
        "backdrop_path": backdropPath,
        "belongs_to_collection": belongsToCollection?.toJson(),
        "budget": budget,
        "genres": genres == null ? [] : List<dynamic>.from(genres!.map((x) => x.toJson())),
        "homepage": homepage,
        "id": id,
        "imdb_id": imdbId,
        "origin_country": originCountry == null ? [] : List<dynamic>.from(originCountry!.map((x) => x)),
        "original_language": originalLanguage,
        "original_title": originalTitle,
        "overview": overview,
        "popularity": popularity,
        "poster_path": posterPath,
        "production_companies": productionCompanies == null ? [] : List<dynamic>.from(productionCompanies!.map((x) => x.toJson())),
        "production_countries": productionCountries == null ? [] : List<dynamic>.from(productionCountries!.map((x) => x.toJson())),
        "release_date": releaseDate == null ? null : "${releaseDate!.year.toString().padLeft(4, '0')}-${releaseDate!.month.toString().padLeft(2, '0')}-${releaseDate!.day.toString().padLeft(2, '0')}",
        "revenue": revenue,
        "runtime": runtime,
        "softcore": softcore,
        "spoken_languages": spokenLanguages == null ? [] : List<dynamic>.from(spokenLanguages!.map((x) => x.toJson())),
        "status": status,
        "tagline": tagline,
        "title": title,
        "video": video,
        "vote_average": voteAverage,
        "vote_count": voteCount,
        "credits": credits?.toJson(),
        "external_ids": externalIds?.toJson(),
        "images": images?.toJson(),
        "keywords": keywords?.toJson(),
        "release_dates": releaseDates?.toJson(),
        "videos": videos?.toJson(),
    };
}

class BelongsToCollection {
    final int? id;
    final String? name;
    final String? posterPath;
    final String? backdropPath;

    BelongsToCollection({
        this.id,
        this.name,
        this.posterPath,
        this.backdropPath,
    });

    BelongsToCollection copyWith({
        int? id,
        String? name,
        String? posterPath,
        String? backdropPath,
    }) => 
        BelongsToCollection(
            id: id ?? this.id,
            name: name ?? this.name,
            posterPath: posterPath ?? this.posterPath,
            backdropPath: backdropPath ?? this.backdropPath,
        );

    factory BelongsToCollection.fromRawJson(String str) => BelongsToCollection.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory BelongsToCollection.fromJson(Map<String, dynamic> json) => BelongsToCollection(
        id: json["id"],
        name: json["name"],
        posterPath: json["poster_path"],
        backdropPath: json["backdrop_path"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "poster_path": posterPath,
        "backdrop_path": backdropPath,
    };
}

class Credits {
    final List<Cast>? cast;
    final List<Cast>? crew;

    Credits({
        this.cast,
        this.crew,
    });

    Credits copyWith({
        List<Cast>? cast,
        List<Cast>? crew,
    }) => 
        Credits(
            cast: cast ?? this.cast,
            crew: crew ?? this.crew,
        );

    factory Credits.fromRawJson(String str) => Credits.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Credits.fromJson(Map<String, dynamic> json) => Credits(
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
    final int? gender;
    final int? id;
    final String? knownForDepartment;
    final String? name;
    final String? originalName;
    final double? popularity;
    final String? profilePath;
    final int? castId;
    final String? character;
    final String? creditId;
    final int? order;
    final String? department;
    final String? job;

    Cast({
        this.adult,
        this.gender,
        this.id,
        this.knownForDepartment,
        this.name,
        this.originalName,
        this.popularity,
        this.profilePath,
        this.castId,
        this.character,
        this.creditId,
        this.order,
        this.department,
        this.job,
    });

    Cast copyWith({
        bool? adult,
        int? gender,
        int? id,
        String? knownForDepartment,
        String? name,
        String? originalName,
        double? popularity,
        String? profilePath,
        int? castId,
        String? character,
        String? creditId,
        int? order,
        String? department,
        String? job,
    }) => 
        Cast(
            adult: adult ?? this.adult,
            gender: gender ?? this.gender,
            id: id ?? this.id,
            knownForDepartment: knownForDepartment ?? this.knownForDepartment,
            name: name ?? this.name,
            originalName: originalName ?? this.originalName,
            popularity: popularity ?? this.popularity,
            profilePath: profilePath ?? this.profilePath,
            castId: castId ?? this.castId,
            character: character ?? this.character,
            creditId: creditId ?? this.creditId,
            order: order ?? this.order,
            department: department ?? this.department,
            job: job ?? this.job,
        );

    factory Cast.fromRawJson(String str) => Cast.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Cast.fromJson(Map<String, dynamic> json) => Cast(
        adult: json["adult"],
        gender: json["gender"],
        id: json["id"],
        knownForDepartment: json["known_for_department"],
        name: json["name"],
        originalName: json["original_name"],
        popularity: json["popularity"]?.toDouble(),
        profilePath: json["profile_path"],
        castId: json["cast_id"],
        character: json["character"],
        creditId: json["credit_id"],
        order: json["order"],
        department: json["department"],
        job: json["job"],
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
        "cast_id": castId,
        "character": character,
        "credit_id": creditId,
        "order": order,
        "department": department,
        "job": job,
    };
}

class ExternalIds {
    final String? imdbId;
    final String? wikidataId;
    final String? facebookId;
    final String? instagramId;
    final String? twitterId;

    ExternalIds({
        this.imdbId,
        this.wikidataId,
        this.facebookId,
        this.instagramId,
        this.twitterId,
    });

    ExternalIds copyWith({
        String? imdbId,
        String? wikidataId,
        String? facebookId,
        String? instagramId,
        String? twitterId,
    }) => 
        ExternalIds(
            imdbId: imdbId ?? this.imdbId,
            wikidataId: wikidataId ?? this.wikidataId,
            facebookId: facebookId ?? this.facebookId,
            instagramId: instagramId ?? this.instagramId,
            twitterId: twitterId ?? this.twitterId,
        );

    factory ExternalIds.fromRawJson(String str) => ExternalIds.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ExternalIds.fromJson(Map<String, dynamic> json) => ExternalIds(
        imdbId: json["imdb_id"],
        wikidataId: json["wikidata_id"],
        facebookId: json["facebook_id"],
        instagramId: json["instagram_id"],
        twitterId: json["twitter_id"],
    );

    Map<String, dynamic> toJson() => {
        "imdb_id": imdbId,
        "wikidata_id": wikidataId,
        "facebook_id": facebookId,
        "instagram_id": instagramId,
        "twitter_id": twitterId,
    };
}

class Genre {
    final int? id;
    final String? name;

    Genre({
        this.id,
        this.name,
    });

    Genre copyWith({
        int? id,
        String? name,
    }) => 
        Genre(
            id: id ?? this.id,
            name: name ?? this.name,
        );

    factory Genre.fromRawJson(String str) => Genre.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Genre.fromJson(Map<String, dynamic> json) => Genre(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Images {
    final List<Backdrop>? backdrops;
    final List<Backdrop>? logos;
    final List<Backdrop>? posters;

    Images({
        this.backdrops,
        this.logos,
        this.posters,
    });

    Images copyWith({
        List<Backdrop>? backdrops,
        List<Backdrop>? logos,
        List<Backdrop>? posters,
    }) => 
        Images(
            backdrops: backdrops ?? this.backdrops,
            logos: logos ?? this.logos,
            posters: posters ?? this.posters,
        );

    factory Images.fromRawJson(String str) => Images.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Images.fromJson(Map<String, dynamic> json) => Images(
        backdrops: json["backdrops"] == null ? [] : List<Backdrop>.from(json["backdrops"]!.map((x) => Backdrop.fromJson(x))),
        logos: json["logos"] == null ? [] : List<Backdrop>.from(json["logos"]!.map((x) => Backdrop.fromJson(x))),
        posters: json["posters"] == null ? [] : List<Backdrop>.from(json["posters"]!.map((x) => Backdrop.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "backdrops": backdrops == null ? [] : List<dynamic>.from(backdrops!.map((x) => x.toJson())),
        "logos": logos == null ? [] : List<dynamic>.from(logos!.map((x) => x.toJson())),
        "posters": posters == null ? [] : List<dynamic>.from(posters!.map((x) => x.toJson())),
    };
}

class Backdrop {
    final double? aspectRatio;
    final int? height;
    final String? iso31661;
    final String? iso6391;
    final String? filePath;
    final double? voteAverage;
    final int? voteCount;
    final int? width;

    Backdrop({
        this.aspectRatio,
        this.height,
        this.iso31661,
        this.iso6391,
        this.filePath,
        this.voteAverage,
        this.voteCount,
        this.width,
    });

    Backdrop copyWith({
        double? aspectRatio,
        int? height,
        String? iso31661,
        String? iso6391,
        String? filePath,
        double? voteAverage,
        int? voteCount,
        int? width,
    }) => 
        Backdrop(
            aspectRatio: aspectRatio ?? this.aspectRatio,
            height: height ?? this.height,
            iso31661: iso31661 ?? this.iso31661,
            iso6391: iso6391 ?? this.iso6391,
            filePath: filePath ?? this.filePath,
            voteAverage: voteAverage ?? this.voteAverage,
            voteCount: voteCount ?? this.voteCount,
            width: width ?? this.width,
        );

    factory Backdrop.fromRawJson(String str) => Backdrop.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Backdrop.fromJson(Map<String, dynamic> json) => Backdrop(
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

class Keywords {
    final List<Genre>? keywords;

    Keywords({
        this.keywords,
    });

    Keywords copyWith({
        List<Genre>? keywords,
    }) => 
        Keywords(
            keywords: keywords ?? this.keywords,
        );

    factory Keywords.fromRawJson(String str) => Keywords.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Keywords.fromJson(Map<String, dynamic> json) => Keywords(
        keywords: json["keywords"] == null ? [] : List<Genre>.from(json["keywords"]!.map((x) => Genre.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "keywords": keywords == null ? [] : List<dynamic>.from(keywords!.map((x) => x.toJson())),
    };
}

class ProductionCompany {
    final int? id;
    final String? logoPath;
    final String? name;
    final String? originCountry;

    ProductionCompany({
        this.id,
        this.logoPath,
        this.name,
        this.originCountry,
    });

    ProductionCompany copyWith({
        int? id,
        String? logoPath,
        String? name,
        String? originCountry,
    }) => 
        ProductionCompany(
            id: id ?? this.id,
            logoPath: logoPath ?? this.logoPath,
            name: name ?? this.name,
            originCountry: originCountry ?? this.originCountry,
        );

    factory ProductionCompany.fromRawJson(String str) => ProductionCompany.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ProductionCompany.fromJson(Map<String, dynamic> json) => ProductionCompany(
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

class ProductionCountry {
    final String? iso31661;
    final String? name;

    ProductionCountry({
        this.iso31661,
        this.name,
    });

    ProductionCountry copyWith({
        String? iso31661,
        String? name,
    }) => 
        ProductionCountry(
            iso31661: iso31661 ?? this.iso31661,
            name: name ?? this.name,
        );

    factory ProductionCountry.fromRawJson(String str) => ProductionCountry.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ProductionCountry.fromJson(Map<String, dynamic> json) => ProductionCountry(
        iso31661: json["iso_3166_1"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "iso_3166_1": iso31661,
        "name": name,
    };
}

class ReleaseDates {
    final List<Result>? results;

    ReleaseDates({
        this.results,
    });

    ReleaseDates copyWith({
        List<Result>? results,
    }) => 
        ReleaseDates(
            results: results ?? this.results,
        );

    factory ReleaseDates.fromRawJson(String str) => ReleaseDates.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ReleaseDates.fromJson(Map<String, dynamic> json) => ReleaseDates(
        results: json["results"] == null ? [] : List<Result>.from(json["results"]!.map((x) => Result.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "results": results == null ? [] : List<dynamic>.from(results!.map((x) => x.toJson())),
    };
}

class Result {
    final String? iso31661;
    final List<ReleaseDate>? releaseDates;

    Result({
        this.iso31661,
        this.releaseDates,
    });

    Result copyWith({
        String? iso31661,
        List<ReleaseDate>? releaseDates,
    }) => 
        Result(
            iso31661: iso31661 ?? this.iso31661,
            releaseDates: releaseDates ?? this.releaseDates,
        );

    factory Result.fromRawJson(String str) => Result.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Result.fromJson(Map<String, dynamic> json) => Result(
        iso31661: json["iso_3166_1"],
        releaseDates: json["release_dates"] == null ? [] : List<ReleaseDate>.from(json["release_dates"]!.map((x) => ReleaseDate.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "iso_3166_1": iso31661,
        "release_dates": releaseDates == null ? [] : List<dynamic>.from(releaseDates!.map((x) => x.toJson())),
    };
}

class ReleaseDate {
    final String? certification;
    final List<String>? descriptors;
    final String? iso6391;
    final String? note;
    final DateTime? releaseDate;
    final int? type;

    ReleaseDate({
        this.certification,
        this.descriptors,
        this.iso6391,
        this.note,
        this.releaseDate,
        this.type,
    });

    ReleaseDate copyWith({
        String? certification,
        List<String>? descriptors,
        String? iso6391,
        String? note,
        DateTime? releaseDate,
        int? type,
    }) => 
        ReleaseDate(
            certification: certification ?? this.certification,
            descriptors: descriptors ?? this.descriptors,
            iso6391: iso6391 ?? this.iso6391,
            note: note ?? this.note,
            releaseDate: releaseDate ?? this.releaseDate,
            type: type ?? this.type,
        );

    factory ReleaseDate.fromRawJson(String str) => ReleaseDate.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ReleaseDate.fromJson(Map<String, dynamic> json) => ReleaseDate(
        certification: json["certification"],
        descriptors: json["descriptors"] == null ? [] : List<String>.from(json["descriptors"]!.map((x) => x)),
        iso6391: json["iso_639_1"],
        note: json["note"],
        releaseDate: parseJsonDate(json["release_date"]),
        type: json["type"],
    );

    Map<String, dynamic> toJson() => {
        "certification": certification,
        "descriptors": descriptors == null ? [] : List<dynamic>.from(descriptors!.map((x) => x)),
        "iso_639_1": iso6391,
        "note": note,
        "release_date": releaseDate?.toIso8601String(),
        "type": type,
    };
}

class SpokenLanguage {
    final String? englishName;
    final String? iso6391;
    final String? name;

    SpokenLanguage({
        this.englishName,
        this.iso6391,
        this.name,
    });

    SpokenLanguage copyWith({
        String? englishName,
        String? iso6391,
        String? name,
    }) => 
        SpokenLanguage(
            englishName: englishName ?? this.englishName,
            iso6391: iso6391 ?? this.iso6391,
            name: name ?? this.name,
        );

    factory SpokenLanguage.fromRawJson(String str) => SpokenLanguage.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory SpokenLanguage.fromJson(Map<String, dynamic> json) => SpokenLanguage(
        englishName: json["english_name"],
        iso6391: json["iso_639_1"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "english_name": englishName,
        "iso_639_1": iso6391,
        "name": name,
    };
}

class Videos {
    final List<MovieDetailResult>? results;

    Videos({this.results});

    Videos copyWith({List<MovieDetailResult>? results}) =>
        Videos(results: results ?? this.results);

    factory Videos.fromRawJson(String str) => Videos.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Videos.fromJson(Map<String, dynamic> json) => Videos(
        results: json["results"] == null ? [] : List<MovieDetailResult>.from(json["results"]!.map((x) => MovieDetailResult.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "results": results == null ? [] : List<dynamic>.from(results!.map((x) => x.toJson())),
    };
}

class MovieDetailResult {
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

    MovieDetailResult({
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

    MovieDetailResult copyWith({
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
        MovieDetailResult(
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

    factory MovieDetailResult.fromRawJson(String str) => MovieDetailResult.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MovieDetailResult.fromJson(Map<String, dynamic> json) => MovieDetailResult(
        iso6391: json["iso_639_1"],
        iso31661: json["iso_3166_1"],
        name: json["name"],
        key: json["key"],
        site: json["site"],
        size: json["size"],
        type: json["type"],
        official: json["official"],
        id: json["id"],
        publishedAt: parseJsonDate(json["published_at"]),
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
