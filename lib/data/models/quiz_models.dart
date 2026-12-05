// lib/data/models/quiz_models.dart
// "Kim Bu?" oyunu modelleri. Supabase `quiz_get_round` RPC çıktısını karşılar.
import 'package:flutter/material.dart';

/// Oyun seviyeleri. `value`, sunucudaki `p_level` ile birebir aynıdır.
///
/// Zorluk sunucuda "ünlülük diliminden" gelir (bkz. `quiz_people.tier`):
/// Çaylak = en tanınmış %25, Orta = ilk %50, Uzman = %25-%75, Filmolog =
/// %50-%100. Şıklar seviye yükseldikçe daha benzer (aynı meslek/cinsiyet,
/// yakın tanınırlık) seçilir; Filmolog'da şık yoktur, isim yazılır.
enum QuizLevel {
  caylak(
    1,
    'Çaylak',
    'En ünlü yüzler, 3 şık',
    Icons.movie_outlined,
    10,
  ),
  orta(
    2,
    'Orta',
    'Tanınmış isimler, 4 şık',
    Icons.theaters_outlined,
    15,
  ),
  uzman(
    3,
    'Uzman',
    'Daha az bilinen yüzler, birbirine benzeyen şıklar',
    Icons.local_activity_outlined,
    20,
  ),
  filmolog(
    4,
    'Filmolog',
    'Şık yok: ismi kendin yazarsın',
    Icons.workspace_premium_outlined,
    30,
  );

  const QuizLevel(
    this.value,
    this.label,
    this.description,
    this.icon,
    this.basePoints,
  );

  final int value;
  final String label;
  final String description;
  final IconData icon;

  /// Soru başına ipucusuz, seri bonusuz temel puan.
  final int basePoints;

  /// Çoktan seçmeli mi, yazarak mı?
  bool get hasChoices => this != QuizLevel.filmolog;

  QuizLevel? get harder {
    final i = QuizLevel.values.indexOf(this);
    return i + 1 < QuizLevel.values.length ? QuizLevel.values[i + 1] : null;
  }

  QuizLevel? get easier {
    final i = QuizLevel.values.indexOf(this);
    return i > 0 ? QuizLevel.values[i - 1] : null;
  }
}

class QuizPoster {
  const QuizPoster({this.posterPath, this.year, this.mediaType = 'movie'});

  final String? posterPath;
  final int? year;
  final String mediaType;

  bool get isTv => mediaType == 'tv';

  factory QuizPoster.fromJson(Map<String, dynamic> json) {
    return QuizPoster(
      posterPath: json['poster_path'] as String?,
      year: (json['year'] as num?)?.toInt(),
      mediaType: (json['media_type'] as String?) ?? 'movie',
    );
  }
}

class QuizOption {
  const QuizOption({required this.id, required this.name});

  final int id;
  final String name;

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.personId,
    required this.name,
    required this.department,
    required this.tier,
    this.gender,
    this.profilePath,
    this.posters = const [],
    this.options = const [],
  });

  final int personId;
  final String name;

  /// TMDB `known_for_department`: 'Acting' | 'Directing'.
  final String department;

  /// 1 (en tanınmış) ... 4 (en az tanınmış). Tur içi sıralamada kullanılır.
  final int tier;

  /// TMDB cinsiyet kodu: 1 = kadın, 2 = erkek, 0/null = belirsiz.
  final int? gender;
  final String? profilePath;
  final List<QuizPoster> posters;

  /// Boşsa soru "yazarak cevapla" tipindedir (Filmolog).
  final List<QuizOption> options;

  bool get isMultipleChoice => options.isNotEmpty;

  /// İpucu 1: meslek + cinsiyet. Örn. "Kadın oyuncu", "Yönetmen".
  String get roleLabel {
    final isDirector = department == 'Directing';
    switch (gender) {
      case 1:
        return isDirector ? 'Kadın yönetmen' : 'Kadın oyuncu';
      case 2:
        return isDirector ? 'Erkek yönetmen' : 'Erkek oyuncu';
      default:
        return isDirector ? 'Yönetmen' : 'Oyuncu';
    }
  }

  /// İpucu 2 (yazarak cevap): her kelimenin yalnızca ilk harfi görünür.
  /// "Catherine Tate" -> "C _ _ _ _ _ _ _ _   T _ _"
  String get maskedName {
    final letter = RegExp(r'\p{L}', unicode: true);
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.map((word) {
      final chars = word.split('');
      final out = <String>[chars.first];
      for (final ch in chars.skip(1)) {
        out.add(letter.hasMatch(ch) ? '_' : ch);
      }
      return out.join(' ');
    }).join('   ');
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawPosters = json['posters'];
    final rawOptions = json['options'];

    return QuizQuestion(
      personId: (json['person_id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      department: (json['department'] as String?) ?? 'Acting',
      tier: (json['tier'] as num?)?.toInt() ?? 1,
      gender: (json['gender'] as num?)?.toInt(),
      profilePath: json['profile_path'] as String?,
      posters: rawPosters is List
          ? rawPosters
                .whereType<Map>()
                .map((e) => QuizPoster.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      options: rawOptions is List
          ? rawOptions
                .whereType<Map>()
                .map((e) => QuizOption.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }
}

class QuizRound {
  const QuizRound({required this.level, required this.questions, this.daily});

  final int level;

  /// Günlük tur ise tarih (yyyy-MM-dd), serbest turda null.
  final String? daily;
  final List<QuizQuestion> questions;

  factory QuizRound.fromJson(Map<String, dynamic> json) {
    final raw = json['questions'];
    return QuizRound(
      level: (json['level'] as num?)?.toInt() ?? 1,
      daily: json['daily'] as String?,
      questions: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) => QuizQuestion.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }
}
