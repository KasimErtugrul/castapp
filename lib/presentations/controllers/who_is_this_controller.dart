// lib/presentations/controllers/who_is_this_controller.dart
// "Kim Bu?" oyununun durum makinesi.
//
// Zorluk algoritması (üç katman):
//  1) Seviye -> sunucu, kişileri "ünlülük" (toplam vote_count) dilimlerinden
//     seçer. Çaylak en tanınmışlar, Filmolog en az tanınmışlar.
//  2) Şıklar -> Çaylak'ta cinsiyeti farklı (kolay elenir), Orta/Uzman'da aynı
//     meslek + yakın tanınırlıkta (zor ayırt edilir) yanlış şıklar seçilir;
//     Filmolog'da şık yoktur.
//  3) Tur içi tırmanış + öneri -> tur kolaydan zora sıralanır (ısınma), tur
//     sonunda başarı oranına göre bir üst/alt seviye önerilir.
import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings/settings_service.dart';
import '../../app/utils/quiz_answer_matcher.dart';
import '../../data/datasource/remote/quiz_service.dart';
import '../../data/models/quiz_models.dart';

enum QuizPhase { picking, loading, playing, finished, error }

enum AnswerState { pending, correct, wrong }

/// Tur özetinde gösterilen tek bir cevap kaydı.
class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.question,
    required this.correct,
    required this.points,
    required this.hints,
    this.given,
  });

  final QuizQuestion question;
  final bool correct;
  final int points;
  final int hints;

  /// Kullanıcının verdiği cevap (boş geçildiyse null).
  final String? given;
}

/// Tur sonunda gösterilen seviye önerisi.
class QuizAdvice {
  const QuizAdvice({required this.message, this.suggested});

  final String message;

  /// Önerilen seviye; null ise yalnızca bilgilendirme mesajıdır.
  final QuizLevel? suggested;
}

class WhoIsThisController extends GetxController {
  WhoIsThisController({required QuizService service}) : _service = service;

  final QuizService _service;
  final Random _rng = Random();

  /// Tur başına soru sayısı: Ayarlar > Oyun > "Tur soru sayısı".
  /// Ayar servisi yoksa 10 kullanılır.
  int get roundSize =>
      SettingsService.tryGet()?.quizRoundSize.value ?? 10;

  static const int maxHints = 3;

  /// İpuçları açık mı? Ayarlar > Oyun > "İpuçları".
  bool get hintsEnabled =>
      SettingsService.tryGet()?.quizHintsEnabled.value ?? true;

  /// Etkin ipucu hakkı: ipuçları kapalıysa 0.
  int get effectiveMaxHints => hintsEnabled ? maxHints : 0;

  /// Her ipucu temel puandan %25 götürür; en az %25'i kalır.
  static const double hintPenalty = 0.25;

  /// Üst üste her doğru için +%10 seri bonusu, en çok +%50.
  static const double streakBonusStep = 0.10;
  static const int streakBonusCap = 5;

  static const String _prefsBestPrefix = 'quiz_best_';

  // --- Oyun akışı -----------------------------------------------------------
  final Rx<QuizPhase> phase = QuizPhase.picking.obs;
  final Rx<QuizLevel> level = QuizLevel.caylak.obs;
  final RxBool daily = false.obs;
  final RxString errorMessage = ''.obs;

  // --- Tur durumu -----------------------------------------------------------
  final RxList<QuizQuestion> questions = <QuizQuestion>[].obs;
  final RxInt index = 0.obs;
  final RxInt score = 0.obs;
  final RxInt streak = 0.obs;
  final RxInt bestStreak = 0.obs;
  final RxList<QuizAnswerRecord> history = <QuizAnswerRecord>[].obs;

  // --- Aktif soru durumu ----------------------------------------------------
  final Rx<AnswerState> answerState = AnswerState.pending.obs;
  final RxInt hintsUsed = 0.obs;
  final RxList<int> eliminated = <int>[].obs;
  final RxnInt selectedOptionId = RxnInt();
  final RxInt lastPoints = 0.obs;
  final RxnString lastGiven = RxnString();

  // --- Kalıcı en iyi skorlar (seviye değeri -> puan) -------------------------
  final RxMap<int, int> bestScores = <int, int>{}.obs;
  final RxBool newBest = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadBestScores();
  }

  // ---------------------------------------------------------------------------
  // Türetilmiş değerler
  // ---------------------------------------------------------------------------

  QuizQuestion? get currentQuestion {
    final i = index.value;
    return i >= 0 && i < questions.length ? questions[i] : null;
  }

  bool get isLastQuestion => index.value + 1 >= questions.length;

  int get correctCount => history.where((r) => r.correct).length;

  int get totalHintsUsed => history.fold<int>(0, (sum, r) => sum + r.hints);

  double get accuracy =>
      questions.isEmpty ? 0 : correctCount / questions.length;

  bool get canUseHint =>
      answerState.value == AnswerState.pending &&
      hintsUsed.value < effectiveMaxHints;

  /// Şu an bir sonraki doğru cevabın değeri (ipucu kullanıldıkça düşer).
  int get currentWorth =>
      _pointsFor(level.value, hintsUsed.value, streak.value);

  int? bestScoreFor(QuizLevel l) => bestScores[l.value];

  /// Başarı oranına göre uyarlanan seviye önerisi.
  QuizAdvice? get advice {
    final l = level.value;
    final acc = accuracy;
    if (acc >= 0.8) {
      final harder = l.harder;
      if (harder != null) {
        return QuizAdvice(
          message: 'Rahat geçtin! ${harder.label} seviyesini deneyebilirsin.',
          suggested: harder,
        );
      }
      return const QuizAdvice(
        message: 'Filmolog seviyesinde bu başarı az görülür. Tebrikler!',
      );
    }
    if (acc <= 0.3) {
      final easier = l.easier;
      if (easier != null) {
        return QuizAdvice(
          message: 'Bu tur zorlu geçti. ${easier.label} seviyesi daha keyifli olabilir.',
          suggested: easier,
        );
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Seviye seçimi ve tur başlatma
  // ---------------------------------------------------------------------------

  void selectLevel(QuizLevel l) => level.value = l;

  void setDaily(bool value) => daily.value = value;

  Future<void> start() async {
    if (phase.value == QuizPhase.loading) return;

    phase.value = QuizPhase.loading;
    errorMessage.value = '';

    try {
      final round = await _service.fetchRound(
        level: level.value,
        count: roundSize,
        daily: daily.value,
      );
      if (round.questions.isEmpty) {
        throw const QuizException('Bu seviye için soru bulunamadı.');
      }

      _resetRound();
      questions.assignAll(_rampUp(round.questions));
      phase.value = QuizPhase.playing;
    } on QuizException catch (e) {
      errorMessage.value = e.message;
      phase.value = QuizPhase.error;
    } catch (_) {
      errorMessage.value = 'Bir sorun oluştu. Lütfen tekrar deneyin.';
      phase.value = QuizPhase.error;
    }
  }

  /// Günlük tur aynı soruları tekrar vereceğinden, "tekrar oyna" günlükten
  /// serbest moda geçer.
  Future<void> playAgain() {
    daily.value = false;
    return start();
  }

  Future<void> playLevel(QuizLevel l) {
    level.value = l;
    daily.value = false;
    return start();
  }

  void backToPicker() {
    phase.value = QuizPhase.picking;
  }

  /// Turu kolaydan zora sıralar (tier 1 = en tanınmış). Aynı tier içindeki
  /// sunucu sırası (rastgele) korunur.
  List<QuizQuestion> _rampUp(List<QuizQuestion> raw) {
    final indexed = raw.asMap().entries.toList()
      ..sort((a, b) {
        final byTier = a.value.tier.compareTo(b.value.tier);
        return byTier != 0 ? byTier : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }

  void _resetRound() {
    questions.clear();
    history.clear();
    index.value = 0;
    score.value = 0;
    streak.value = 0;
    bestStreak.value = 0;
    newBest.value = false;
    _resetQuestionState();
  }

  void _resetQuestionState() {
    answerState.value = AnswerState.pending;
    hintsUsed.value = 0;
    eliminated.clear();
    selectedOptionId.value = null;
    lastPoints.value = 0;
    lastGiven.value = null;
  }

  // ---------------------------------------------------------------------------
  // İpuçları
  // ---------------------------------------------------------------------------
  // 1. ipucu: meslek + cinsiyet
  // 2. ipucu: çoktan seçmelide bir yanlış şıkkı eler; yazarak cevapta isim
  //           maskesini (baş harfler) açar
  // 3. ipucu: bulanık profil fotoğrafı

  void useHint() {
    final q = currentQuestion;
    if (q == null || !canUseHint) return;

    hintsUsed.value += 1;
    if (hintsUsed.value == 2 && q.isMultipleChoice) {
      _eliminateOneWrongOption(q);
    }
    _hapticSelection();
  }

  /// Ayarlar > Görünüm > "Titreşim geri bildirimi" kapalıysa sessiz.
  void _hapticSelection() {
    if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
      HapticFeedback.selectionClick();
    }
  }

  void _hapticLight() {
    if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
      HapticFeedback.lightImpact();
    }
  }

  void _hapticMedium() {
    if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
      HapticFeedback.mediumImpact();
    }
  }

  void _eliminateOneWrongOption(QuizQuestion q) {
    final wrong = q.options
        .where((o) => o.id != q.personId && !eliminated.contains(o.id))
        .toList();
    // En az iki şık (doğru + 1 yanlış) kalmalı.
    if (wrong.length <= 1) return;
    wrong.shuffle(_rng);
    eliminated.add(wrong.first.id);
  }

  // ---------------------------------------------------------------------------
  // Cevaplama
  // ---------------------------------------------------------------------------

  void answerChoice(QuizOption option) {
    final q = currentQuestion;
    if (q == null || answerState.value != AnswerState.pending) return;
    if (eliminated.contains(option.id)) return;

    selectedOptionId.value = option.id;
    _finalize(q, correct: option.id == q.personId, given: option.name);
  }

  void answerTyped(String text) {
    final q = currentQuestion;
    final typed = text.trim();
    if (q == null || answerState.value != AnswerState.pending) return;
    if (typed.isEmpty) return;

    _finalize(q, correct: QuizAnswerMatcher.isMatch(typed, q.name), given: typed);
  }

  /// "Bilmiyorum / Geç": yanlış sayılır, seri sıfırlanır.
  void skip() {
    final q = currentQuestion;
    if (q == null || answerState.value != AnswerState.pending) return;
    _finalize(q, correct: false);
  }

  void _finalize(QuizQuestion q, {required bool correct, String? given}) {
    final hints = hintsUsed.value;
    var points = 0;

    if (correct) {
      points = _pointsFor(level.value, hints, streak.value);
      score.value += points;
      streak.value += 1;
      if (streak.value > bestStreak.value) bestStreak.value = streak.value;
      _hapticLight();
    } else {
      streak.value = 0;
      _hapticMedium();
    }

    lastPoints.value = points;
    lastGiven.value = given;
    history.add(
      QuizAnswerRecord(
        question: q,
        correct: correct,
        points: points,
        hints: hints,
        given: given,
      ),
    );
    answerState.value = correct ? AnswerState.correct : AnswerState.wrong;

    // Sunucuya kayıt: oyunu bekletmez, hata fırlatmaz.
    unawaited(
      _service.recordAnswer(
        personId: q.personId,
        level: level.value,
        correct: correct,
        hints: hints,
        daily: daily.value,
      ),
    );
  }

  void next() {
    if (answerState.value == AnswerState.pending) return;
    if (isLastQuestion) {
      _finish();
      return;
    }
    _resetQuestionState();
    index.value += 1;
  }

  // ---------------------------------------------------------------------------
  // Puanlama
  // ---------------------------------------------------------------------------

  /// puan = temel * ipucu çarpanı * seri çarpanı
  ///   ipucu çarpanı = max(0.25, 1 - 0.25 * ipucu)
  ///   seri çarpanı  = 1 + 0.10 * min(önceki seri, 5)
  int _pointsFor(QuizLevel l, int hints, int streakBefore) {
    final hintFactor = max(0.25, 1 - hintPenalty * hints);
    final streakFactor = 1 + streakBonusStep * min(streakBefore, streakBonusCap);
    return (l.basePoints * hintFactor * streakFactor).round();
  }

  // ---------------------------------------------------------------------------
  // Tur sonu ve kalıcı en iyi skor
  // ---------------------------------------------------------------------------

  void _finish() {
    final key = level.value.value;
    final previous = bestScores[key] ?? 0;
    if (score.value > previous) {
      newBest.value = true;
      bestScores[key] = score.value;
      _saveBestScore(key, score.value);
    }
    phase.value = QuizPhase.finished;
  }

  Future<void> _loadBestScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final l in QuizLevel.values) {
        final saved = prefs.getInt('$_prefsBestPrefix${l.value}');
        if (saved != null) bestScores[l.value] = saved;
      }
    } catch (_) {
      // En iyi skor kritik değil; okunamazsa boş kalır.
    }
  }

  Future<void> _saveBestScore(int levelValue, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('$_prefsBestPrefix$levelValue', value);
    } catch (_) {
      // Yazılamazsa oturum boyunca bellekte kalır.
    }
  }

  /// Ayarlar sayfasından çağrılır: tüm seviyelerin rekorlarını
  /// (bellek + kalıcı depo) sıfırlar. Başarıyla silinen anahtar sayısı.
  Future<int> resetBestScores() async {
    bestScores.clear();
    var removed = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith(_prefsBestPrefix))
          .toList();
      for (final k in keys) {
        await prefs.remove(k);
        removed++;
      }
    } catch (_) {
      // Silinemezse bellek yine de sıfırlanır.
    }
    return removed;
  }
}
