// lib/app/utils/quiz_answer_matcher.dart
// "Kim Bu?" Filmolog seviyesinde yazılan cevabı doğrular.
//
// Neden bulanık eşleşme? TMDB tr-TR yerelleştirmesi bazı isimleri Türkçe
// harflerle yazıyor ("Akira Kurosava", "Emiko Takeuçi"). Oyuncu ise
// "Kurosawa" / "Takeuchi" yazar. Bu yüzden iki tarafı da aynı kalıba
// indirip küçük yazım farklarına (Levenshtein) tolerans tanırız.
import 'dart:math';

class QuizAnswerMatcher {
  QuizAnswerMatcher._();

  /// [input] kullanıcının yazdığı, [expectedName] doğru isimdir.
  ///
  /// Kabul edilenler: tam isim, "ad soyad" (ara isimler atlanarak) ve yalnızca
  /// soyad. Büyük/küçük harf, aksan, tire/kesme ve w/v, ç/ch, ş/sh gibi
  /// yaygın yazım farkları önemsizdir.
  static bool isMatch(String input, String expectedName) {
    final typed = _stripSuffix(normalize(input));
    final expected = _stripSuffix(normalize(expectedName));
    if (typed.isEmpty || expected.isEmpty) return false;

    final tokens = expected.split(' ');
    final candidates = <String>{expected};
    if (tokens.length >= 2) {
      candidates.add(tokens.last); // yalnızca soyad
      if (tokens.length > 2) {
        candidates.add('${tokens.first} ${tokens.last}'); // ara isimsiz
      }
    }

    for (final candidate in candidates) {
      // Çok kısa soyadlar ("Li", "Ma") tek başına kabul edilmez.
      if (candidate != expected && candidate.length < 4) continue;
      if (_within(typed, candidate)) return true;
    }
    return false;
  }

  /// Karşılaştırma için kanonik biçim: küçük harf, aksansız, yalnızca
  /// a-z0-9 ve tek boşluk; ardından yaygın fonetik indirgemeler.
  static String normalize(String text) {
    var t = text.trim();
    if (t.isEmpty) return '';

    // Dart'ın toLowerCase'i yerelden bağımsızdır: 'İ' -> 'i̇' (birleşik nokta)
    // olur. Türkçe i/ı/İ/I dörtlüsünü önceden tek 'i'ye indiriyoruz.
    t = t
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .replaceAll('ı', 'i')
        .toLowerCase();

    final folded = StringBuffer();
    for (final rune in t.runes) {
      final ch = String.fromCharCode(rune);
      folded.write(_fold[ch] ?? ch);
    }
    t = folded.toString();

    t = t
        .replaceAll(RegExp(r"['’`]"), '') // O'Brien -> obrien
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ') // tire, nokta vb. -> boşluk
        .replaceAll('ch', 'c') // Takeuchi ~ Takeuçi
        .replaceAll('sh', 's') // Takashi ~ Takaşi
        .replaceAll('w', 'v') // Kurosawa ~ Kurosava
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return t;
  }

  static const Set<String> _suffixes = {'jr', 'sr', 'ii', 'iii', 'iv'};

  /// "Robert Downey Jr." ile "Robert Downey" aynı kişidir: sondaki
  /// Jr/Sr/II/III/IV atılır.
  static String _stripSuffix(String normalized) {
    final tokens = normalized.split(' ');
    if (tokens.length > 1 && _suffixes.contains(tokens.last)) {
      return tokens.sublist(0, tokens.length - 1).join(' ');
    }
    return normalized;
  }

  static bool _within(String typed, String candidate) {
    if (typed == candidate) return true;
    if ((typed.length - candidate.length).abs() > _allowedEdits(candidate)) {
      return false;
    }
    return _levenshtein(typed, candidate) <= _allowedEdits(candidate);
  }

  /// Uzunluğa göre izin verilen yazım hatası: kısa isimlerde sıfır tolerans.
  static int _allowedEdits(String candidate) {
    final n = candidate.length;
    if (n <= 4) return 0;
    if (n <= 7) return 1;
    if (n <= 12) return 2;
    return 3;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (i) => i);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = min(min(curr[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }

  static const Map<String, String> _foldGroups = {
    'a': 'áàâäãåāăą',
    'c': 'çćč',
    'd': 'ďđ',
    'e': 'éèêëēėęě',
    'g': 'ğ',
    'i': 'íìîïīį',
    'l': 'ł',
    'n': 'ñńň',
    'o': 'óòôöõōőø',
    'r': 'ř',
    's': 'şšśș',
    't': 'ťț',
    'u': 'úùûüūůű',
    'y': 'ýÿ',
    'z': 'žźż',
  };

  static final Map<String, String> _fold = _buildFold();

  static Map<String, String> _buildFold() {
    final map = <String, String>{'æ': 'ae', 'œ': 'oe', 'ß': 'ss'};
    _foldGroups.forEach((base, chars) {
      for (final rune in chars.runes) {
        map[String.fromCharCode(rune)] = base;
      }
    });
    return map;
  }
}
