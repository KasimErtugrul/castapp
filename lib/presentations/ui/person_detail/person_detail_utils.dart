
import '../../../data/models/person_detail_model.dart';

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

/// Kartlarda sık görülen TMDB ekip görevlerinin Türkçe etiketleri.
/// Haritada olmayan görevler olduğu gibi (İngilizce) gösterilir.
const Map<String, String> crewJobLabels = {
  // Directing
  'Director': 'Yönetmen',
  'Co-Director': 'Ortak Yönetmen',
  'Assistant Director': 'Yönetmen Yardımcısı',
  'Second Assistant Director': 'İkinci Yönetmen Yardımcısı',
  'Script Supervisor': 'Devamlılık Görevlisi',
  // Writing
  'Writer': 'Senarist',
  'Screenplay': 'Senarist',
  'Screenstory': 'Senaryo Öyküsü',
  'Story': 'Öykü',
  'Original Story': 'Özgün Öykü',
  'Author': 'Yazar',
  'Novel': 'Roman',
  'Theatre Play': 'Tiyatro Oyunu',
  'Characters': 'Karakterler',
  'Dialogue': 'Diyalog',
  'Idea': 'Fikir',
  // Production
  'Producer': 'Yapımcı',
  'Executive Producer': 'Yürütücü Yapımcı',
  'Co-Producer': 'Ortak Yapımcı',
  'Associate Producer': 'Yardımcı Yapımcı',
  'Line Producer': 'Uygulama Yapımcısı',
  'Casting Director': 'Seçmen',
  'Production Manager': 'Yapım Yöneticisi',
  'Production Coordinator': 'Yapım Koordinatörü',
  // Camera
  'Director of Photography': 'Görüntü Yönetmeni',
  'Still Photographer': 'Set Fotoğrafçısı',
  'Camera Operator': 'Kamera Operatörü',
  'First Assistant Camera': 'Birinci Kamera Asistanı',
  'Steadicam Operator': 'Steadicam Operatörü',
  // Sound
  'Original Music Composer': 'Özgün Müzik Bestecisi',
  'Music': 'Müzik',
  'Music Composer': 'Müzik Bestecisi',
  'Songs': 'Şarkılar',
  'Sound Designer': 'Ses Tasarımcısı',
  'Sound Mixer': 'Ses Mikseri',
  'Sound Editor': 'Ses Kurgucu',
  'Sound Re-Recording Mixer': 'Yeniden Miksaj',
  'Foley Artist': 'Foley Sanatçısı',
  'Music Supervisor': 'Müzik Süpervizörü',
  // Editing
  'Editor': 'Kurgu',
  'Colorist': 'Renk Düzenleyici',
  'Assistant Editor': 'Kurgu Asistanı',
  // Art
  'Production Design': 'Yapım Tasarımı',
  'Art Direction': 'Sanat Yönetimi',
  'Set Decoration': 'Dekor',
  'Set Dresser': 'Dekor Ustası',
  // Costume & Make-Up
  'Costume Design': 'Kostüm Tasarımı',
  'Makeup Artist': 'Makyaj Sanatçısı',
  'Hairstylist': 'Saç Stilisti',
  'Key Makeup Artist': 'Baş Makyaj Sanatçısı',
  // Visual Effects
  'Visual Effects Supervisor': 'Görsel Efekt Sorumlusu',
  'Visual Effects Producer': 'Görsel Efekt Yapımcısı',
  'Visual Effects Artist': 'Görsel Efekt Sanatçısı',
  'Animation': 'Animasyon',
  // Crew
  'Stunts': 'Kaskadör',
  'Stunt Coordinator': 'Kaskadör Koordinatörü',
  'Special Effects': 'Özel Efektler',
  'Choreographer': 'Koreograf',
  'Transportation Coordinator': 'Ulaşım Koordinatörü',
  // Lighting
  'Lighting Director': 'Işık Yönetmeni',
  'Gaffer': 'Işık Şefi',
  'Best Boy Electric': 'Elektrik Ekibi Sorumlusu',
};

/// TMDB görev adını Türkçe etikete çevirir; haritada yoksa orijinal döner.
String translateCrewJob(String? job) {
  if (job == null) return '';
  final trimmed = job.trim();
  if (trimmed.isEmpty) return '';
  return crewJobLabels[trimmed] ?? trimmed;
}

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

/// Tek bir yapımın kartı için birleştirilmiş kredi girdisi.
///
/// TMDB'de aynı kişi bir yapımda hem oyuncu (cast) hem de birden fazla
/// ekip görevinde (crew) bulunabilir; bunlar ayrı kayıtlar olarak gelir.
/// Kartların tekrar etmemesi için aynı yapıma ait tüm kayıtlar tek
/// girdide toplanır: ekip görevleri tek satırda ("Yönetmen - Senarist"),
/// karakter de altında gösterilir.
class CreditEntry {
  CreditEntry({
    List<Cast>? castEntries,
    List<Cast>? crewEntries,
  })  : castEntries = castEntries ?? <Cast>[],
        crewEntries = crewEntries ?? <Cast>[];

  /// Bu yapımdaki oyunculuk (cast) kayıtları.
  final List<Cast> castEntries;

  /// Bu yapımdaki ekip (crew) kayıtları.
  final List<Cast> crewEntries;

  bool get hasCast => castEntries.isNotEmpty;
  bool get hasCrew => crewEntries.isNotEmpty;

  /// Kartta sadece ekip görevi varsa eski "isCrew" davranışı korunur.
  bool get isCrew => !hasCast;

  /// Kart başlığını, afişini ve tıklama hedefini belirleyen birincil kayıt.
  Cast get primary => hasCast ? castEntries.first : crewEntries.first;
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

/// Aynı yapıma ait kayıtları tek anahtarda toplayan grup anahtarı.
/// Öncelik: TMDB id + medya tipi; id yoksa creditId; o da yoksa
/// başlık + tarih (ör. bilinmeyen yapım kayıtları için).
String _creditGroupKey(Cast item) {
  final mediaType = (item.mediaType ?? '').trim().toLowerCase();
  final id = item.id;
  if (id != null && id > 0) return '$id|$mediaType';

  final creditId = item.creditId?.trim();
  if (creditId != null && creditId.isNotEmpty) return 'c:$creditId';

  final title = (item.title ?? item.name ?? '').trim().toLowerCase();
  final date = (item.releaseDate ?? item.firstAirDate ?? '').trim();
  return 't:$title|$date';
}

/// Sıralama için girdi tarihini bulur: grup içindeki kayıtlardan
/// ilk çözümlenebilen tarihi kullanır.
DateTime? _entrySortDate(CreditEntry entry) {
  for (final item in [...entry.castEntries, ...entry.crewEntries]) {
    final date = parseSortDate(item);
    if (date != null) return date;
  }
  return null;
}

/// Grup içindeki en yüksek puan / popülerlik (aynı yapımın tüm
/// kayıtları aynı değeri taşır; kayıtlardan biri eksikse diğerinden alınır).
double? _entryMaxOf(CreditEntry entry, double? Function(Cast) pick) {
  double? best;
  for (final item in [...entry.castEntries, ...entry.crewEntries]) {
    final value = pick(item);
    if (value != null && (best == null || value > best)) best = value;
  }
  return best;
}

/// Aynı yapıma ait oyunculuk ve ekip kayıtlarını tek kart girdisinde
/// birleştirir, ardından seçilen sıralamaya göre sıralar.
List<CreditEntry> processAndSortCredits({
  required List<Cast> castList,
  required List<Cast> crewList,
  required int filterIndex,
  required CreditSortOption sortOption,
}) {
  final byKey = <String, CreditEntry>{};
  final orderedKeys = <String>[];

  CreditEntry entryFor(Cast item) {
    final key = _creditGroupKey(item);
    return byKey.putIfAbsent(key, () {
      final entry = CreditEntry();
      byKey[key] = entry;
      orderedKeys.add(key);
      return entry;
    });
  }

  if (filterIndex == 0 || filterIndex == 1) {
    for (final item in castList) {
      entryFor(item).castEntries.add(item);
    }
  }
  if (filterIndex == 0 || filterIndex == 2) {
    for (final item in crewList) {
      entryFor(item).crewEntries.add(item);
    }
  }

  final entries = [for (final key in orderedKeys) byKey[key]!];

  entries.sort((a, b) {
    switch (sortOption) {
      case CreditSortOption.newest:
        final dateA = _entrySortDate(a);
        final dateB = _entrySortDate(b);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateB.compareTo(dateA);
      case CreditSortOption.oldest:
        final dateA = _entrySortDate(a);
        final dateB = _entrySortDate(b);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateA.compareTo(dateB);
      case CreditSortOption.rating:
        final ratingA = _entryMaxOf(a, (item) => item.voteAverage) ?? 0.0;
        final ratingB = _entryMaxOf(b, (item) => item.voteAverage) ?? 0.0;
        return ratingB.compareTo(ratingA);
      case CreditSortOption.popularity:
        final popA = _entryMaxOf(a, (item) => item.popularity) ?? 0.0;
        final popB = _entryMaxOf(b, (item) => item.popularity) ?? 0.0;
        return popB.compareTo(popA);
      case CreditSortOption.alphabetical:
        final titleA = (a.primary.title ?? a.primary.name ?? '').toLowerCase();
        final titleB = (b.primary.title ?? b.primary.name ?? '').toLowerCase();
        return titleA.compareTo(titleB);
    }
  });

  return entries;
}