// lib/presentations/ui/home/widgets/person_card_helpers.dart
// Kişi kartının Türkçe etiket yardımcıları (bölüm, dil, cinsiyet).
const Map<String, String> departmentTr = {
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

const Map<String, String> languageTr = {
  'tr': 'Türkçe',
  'en': 'İngilizce',
  'es': 'İspanyolca',
  'fr': 'Fransızca',
  'de': 'Almanca',
  'it': 'İtalyanca',
  'pt': 'Portekizce',
  'ru': 'Rusça',
  'ja': 'Japonca',
  'ko': 'Korece',
  'zh': 'Çince',
  'cn': 'Çince (Kantonca)',
  'hi': 'Hintçe',
  'ar': 'Arapça',
  'fa': 'Farsça',
  'sv': 'İsveççe',
  'da': 'Danca',
  'no': 'Norveççe',
  'nl': 'Hollandaca',
  'pl': 'Lehçe',
  'th': 'Tayca',
};

String genderLabel(int? gender) {
  switch (gender) {
    case 1:
      return 'Kadın';
    case 2:
      return 'Erkek';
    case 3:
      return 'Non-binary';
    default:
      return '';
  }
}

String languageName(String code) => languageTr[code] ?? code.toUpperCase();
