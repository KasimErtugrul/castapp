// lib/data/models/person_month_event_model.dart
// Supabase `person_month_events` view'ından dönen tek satır:
// bu ay içinde doğum günü / ölüm yıldönümü olan bir kişi.
import 'dart:convert';

// ---- Güvenli dönüştürücüler (PostgREST numeric alanları sayı ya da string gelebilir) ----
double? _asDouble(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _asInt(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

bool _asBool(Object? v, {bool fallback = false}) {
  if (v is bool) return v;
  if (v is String) return v.toLowerCase() == 'true';
  return fallback;
}

String? _asString(Object? v) => v is String && v.isNotEmpty ? v : null;

/// `person_month_events` view'ının bir satırı.
/// event_type: "birthday" | "death_anniversary"
class PersonMonthEventModel {
  final String eventType;
  final int personId;
  final String personName;
  final String? profilePath;
  final String? knownForDepartment;
  final int? gender;
  final double? popularity;
  final String? placeOfBirth;
  final String? birthday; // "yyyy-MM-dd"
  final String? deathday; // "yyyy-MM-dd"
  final int? eventDay; // ayın kaçıncı günü (1..31)
  final bool isToday; // olay bugün mü (Europe/Istanbul)
  final int? years; // birthday: geleceği yaş, death_anniversary: yıl dönümü sayısı
  final bool isAlive;

  const PersonMonthEventModel({
    required this.eventType,
    required this.personId,
    required this.personName,
    this.profilePath,
    this.knownForDepartment,
    this.gender,
    this.popularity,
    this.placeOfBirth,
    this.birthday,
    this.deathday,
    this.eventDay,
    required this.isToday,
    this.years,
    required this.isAlive,
  });

  bool get isBirthday => eventType == 'birthday';
  bool get isDeathAnniversary => eventType == 'death_anniversary';

  factory PersonMonthEventModel.fromJson(Map<String, Object?> json) {
    return PersonMonthEventModel(
      eventType: _asString(json['event_type']) ?? 'birthday',
      personId: _asInt(json['id']) ?? 0,
      personName: _asString(json['name']) ?? 'İsimsiz Kişi',
      profilePath: _asString(json['profile_path']),
      knownForDepartment: _asString(json['known_for_department']),
      gender: _asInt(json['gender']),
      popularity: _asDouble(json['popularity']),
      placeOfBirth: _asString(json['place_of_birth']),
      birthday: _asString(json['birthday']),
      deathday: _asString(json['deathday']),
      eventDay: _asInt(json['event_day']),
      isToday: _asBool(json['is_today']),
      years: _asInt(json['years']),
      isAlive: _asBool(json['is_alive']),
    );
  }

  factory PersonMonthEventModel.fromRawJson(String str) =>
      PersonMonthEventModel.fromJson(json.decode(str) as Map<String, Object?>);

  Map<String, Object?> toJson() => <String, Object?>{
        'event_type': eventType,
        'id': personId,
        'name': personName,
        'profile_path': profilePath,
        'known_for_department': knownForDepartment,
        'gender': gender,
        'popularity': popularity,
        'place_of_birth': placeOfBirth,
        'birthday': birthday,
        'deathday': deathday,
        'event_day': eventDay,
        'is_today': isToday,
        'years': years,
        'is_alive': isAlive,
      };
}
