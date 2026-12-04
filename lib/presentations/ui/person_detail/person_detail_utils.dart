import '../../../../../../../data/models/person_detail_model.dart';

const Map<String, String> departmentLabels = {
  'Acting': 'Oyunculuk',
  'Directing': 'Yönetmenlik',
  'Writing': 'Yazarlık',
  'Production': 'Yapımcılık',
  'Sound': 'Ses',
  'Camera': 'Kamera',
  'Editing': 'Kurgu',
  'Art': 'Sanat',
  'Crew': 'Ekip',
  'Costume & Make-Up': 'Kostüm ve Makyaj',
  'Visual Effects': 'Görsel Efekt',
  'Lighting': 'Işık',
  'Creator': 'Yaratıcı',
};

const Map<String, String> languageLabels = {
  'tr': 'Türkçe', 'en': 'İngilizce', 'es': 'İspanyolca', 'fr': 'Fransızca',
  'de': 'Almanca', 'it': 'İtalyanca', 'pt': 'Portekizce', 'ru': 'Rusça',
  'ja': 'Japonca', 'ko': 'Korece', 'zh': 'Çince', 'cn': 'Çince (Kantonca)',
  'hi': 'Hintçe', 'ar': 'Arapça', 'fa': 'Farsça', 'sv': 'İsveççe',
  'da': 'Danca', 'no': 'Norveççe', 'nl': 'Hollandaca', 'pl': 'Lehçe', 'th': 'Tayca',
};

const List<String> monthsTr = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

String formatDate(DateTime? date) {
  if (date == null) return '-';
  final day = date.day.toString().padLeft(2, '0');
  final month = monthsTr[(date.month - 1).clamp(0, 11)];
  return '$day $month ${date.year}';
}

String calculateAgeSummary(DateTime? birthday, String? deathday) {
  if (birthday == null) return '';
  DateTime? endDate;
  if (deathday != null && deathday.trim().isNotEmpty) {
    endDate = DateTime.tryParse(deathday.trim());
  }
  endDate ??= DateTime.now();

  var age = endDate.year - birthday.year;
  final hasHadBirthday = (endDate.month > birthday.month) ||
      (endDate.month == birthday.month && endDate.day >= birthday.day);
  if (!hasHadBirthday) age--;
  if (age < 0) return '';

  return deathday != null && deathday.trim().isNotEmpty
      ? '$age yaşında vefat etti'
      : '$age yaşında';
}

String genderText(int? gender) {
  switch (gender) {
    case 1: return 'Kadın';
    case 2: return 'Erkek';
    case 3: return 'Non-binary';
    default: return 'Belirtilmemiş';
  }
}

// Yapım sırasındaki yaşı hesaplar
String? calculateAgeAtCredit(DateTime? birthday, String? rawProductionDate) {
  if (birthday == null || rawProductionDate == null || rawProductionDate.trim().isEmpty) return null;

  DateTime? productionDate = DateTime.tryParse(rawProductionDate.trim());
  if (productionDate == null) {
    final yearMatch = RegExp(r'^(\d{4})').firstMatch(rawProductionDate.trim());
    if (yearMatch != null) {
      final year = int.tryParse(yearMatch.group(1)!);
      if (year != null) productionDate = DateTime(year, 1, 1); 
    }
  }
  if (productionDate == null) return null;

  var age = productionDate.year - birthday.year;
  if (productionDate.month < birthday.month ||
      (productionDate.month == birthday.month && productionDate.day < birthday.day)) {
    age--;
  }

  if (age < 0) return null;
  if (age == 0) return 'Bebek';
  return '$age yaşında';
}

enum CreditSortOption {
  newest('En Yeniden Eskiye'),
  oldest('En Eskiden Yeniye'),
  rating('Puana Göre'),
  popularity('Popülerliğe Göre'),
  alphabetical('Alfabetik');

  final String label;
  const CreditSortOption(this.label);
}

class CreditEntry {
  const CreditEntry({required this.cast, required this.isCrew});
  final Cast cast;
  final bool isCrew;
}

DateTime? parseSortDate(Cast item) {
  final raw = (item.releaseDate ?? item.firstAirDate)?.trim();
  if (raw != null && raw.isNotEmpty) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;

    final yearMatch = RegExp(r'^(\d{4})').firstMatch(raw);
    if (yearMatch != null) {
      final year = int.tryParse(yearMatch.group(1)!);
      if (year != null) return DateTime(year, 1, 1);
    }
  }
  return item.firstCreditAirDate;
}

List<CreditEntry> processAndSortCredits({
  required List<Cast> castList,
  required List<Cast> crewList,
  required int filterIndex,
  required CreditSortOption sortOption,
}) {
  final entries = <CreditEntry>[];

  if (filterIndex == 0 || filterIndex == 1) {
    for (final item in castList) {
      entries.add(CreditEntry(cast: item, isCrew: false));
    }
  }
  if (filterIndex == 0 || filterIndex == 2) {
    for (final item in crewList) {
      entries.add(CreditEntry(cast: item, isCrew: true));
    }
  }

  entries.sort((a, b) {
    switch (sortOption) {
      case CreditSortOption.newest:
        final dateA = parseSortDate(a.cast);
        final dateB = parseSortDate(b.cast);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateB.compareTo(dateA);
      case CreditSortOption.oldest:
        final dateA = parseSortDate(a.cast);
        final dateB = parseSortDate(b.cast);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateA.compareTo(dateB);
      case CreditSortOption.rating:
        return (b.cast.voteAverage ?? 0.0).compareTo(a.cast.voteAverage ?? 0.0);
      case CreditSortOption.popularity:
        return (b.cast.popularity ?? 0.0).compareTo(a.cast.popularity ?? 0.0);
      case CreditSortOption.alphabetical:
        final titleA = (a.cast.title ?? a.cast.name ?? '').toLowerCase();
        final titleB = (b.cast.title ?? b.cast.name ?? '').toLowerCase();
        return titleA.compareTo(titleB);
    }
  });

  return entries;
}