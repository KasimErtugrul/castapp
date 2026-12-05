import 'package:castapp/app/utils/quiz_answer_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuizAnswerMatcher.isMatch', () {
    test('TMDB tr-TR transliterasyonuna rağmen doğru yazımı kabul eder', () {
      expect(QuizAnswerMatcher.isMatch('Kurosawa', 'Akira Kurosava'), isTrue);
      expect(
        QuizAnswerMatcher.isMatch('akira kurosawa', 'Akira Kurosava'),
        isTrue,
      );
      expect(QuizAnswerMatcher.isMatch('Takeuchi', 'Emiko Takeuçi'), isTrue);
      expect(
        QuizAnswerMatcher.isMatch('Takashi Miike', 'Takaşi Miike'),
        isTrue,
      );
    });

    test('büyük/küçük harf ve Türkçe i/ı/İ/I farkını yok sayar', () {
      expect(
        QuizAnswerMatcher.isMatch('Kenan İmirzalıoğlu', 'Kenan Imirzalioglu'),
        isTrue,
      );
      expect(
        QuizAnswerMatcher.isMatch('KENAN IMIRZALIOGLU', 'Kenan İmirzalıoğlu'),
        isTrue,
      );
    });

    test('tam isim, soyad ve ara isimsiz yazımı kabul eder', () {
      expect(QuizAnswerMatcher.isMatch('Brad Pitt', 'Brad Pitt'), isTrue);
      expect(QuizAnswerMatcher.isMatch('Pitt', 'Brad Pitt'), isTrue);
      expect(
        QuizAnswerMatcher.isMatch('DiCaprio', 'Leonardo DiCaprio'),
        isTrue,
      );
      expect(
        QuizAnswerMatcher.isMatch('Di Caprio', 'Leonardo DiCaprio'),
        isTrue,
      );
    });

    test('tire, kesme işareti ve Jr/Sr sonekini önemsemez', () {
      expect(
        QuizAnswerMatcher.isMatch('Anya Taylor Joy', 'Anya Taylor-Joy'),
        isTrue,
      );
      expect(QuizAnswerMatcher.isMatch('obrien', "Conan O'Brien"), isTrue);
      expect(
        QuizAnswerMatcher.isMatch('Robert Downey Jr', 'Robert John Downey Jr.'),
        isTrue,
      );
      expect(
        QuizAnswerMatcher.isMatch('Robert Downey', 'Robert John Downey Jr.'),
        isTrue,
      );
    });

    test('küçük yazım hatalarına uzunluğa göre tolerans gösterir', () {
      expect(QuizAnswerMatcher.isMatch('brad pit', 'Brad Pitt'), isTrue);
      expect(
        QuizAnswerMatcher.isMatch('Cate Blanchet', 'Cate Blanchett'),
        isTrue,
      );
    });

    test('başka kişiyi, yalnızca adı veya boş girdiyi reddeder', () {
      expect(QuizAnswerMatcher.isMatch('Tom Hardy', 'Tom Hanks'), isFalse);
      expect(QuizAnswerMatcher.isMatch('Brad', 'Brad Pitt'), isFalse);
      expect(QuizAnswerMatcher.isMatch('Leonardo', 'Leonardo DiCaprio'), isFalse);
      expect(QuizAnswerMatcher.isMatch('', 'Brad Pitt'), isFalse);
      expect(QuizAnswerMatcher.isMatch('   ', 'Brad Pitt'), isFalse);
    });

    test('çok kısa soyadı tek başına kabul etmez', () {
      expect(QuizAnswerMatcher.isMatch('li', 'Jet Li'), isFalse);
      expect(QuizAnswerMatcher.isMatch('Jet Li', 'Jet Li'), isTrue);
    });
  });
}
