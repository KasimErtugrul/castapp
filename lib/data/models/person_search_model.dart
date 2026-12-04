class PersonSearchModel {
  const PersonSearchModel({
    required this.id,
    required this.name,
    this.popularity,
    this.profilePath,
  });

  final int id;
  final String name;
  final double? popularity;
  final String? profilePath;

  factory PersonSearchModel.fromJson(Map<String, dynamic> json) {
    return PersonSearchModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      popularity: (json['popularity'] as num?)?.toDouble(),
      profilePath: json['profile_path'] as String?,
    );
  }
}