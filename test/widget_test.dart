import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizyu/main.dart';
import 'package:quizyu/models/quiz_history.dart';
import 'package:quizyu/models/quiz_question.dart';
import 'package:quizyu/models/quiz_session.dart';
import 'package:quizyu/providers/history_notifier.dart';
import 'package:quizyu/providers/theme_notifier.dart';
import 'package:quizyu/providers/quiz_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuizSession _session({String topic = 'Dart', int total = 4, int correct = 3}) {
  final questions = List<QuizQuestion>.generate(
    total,
    (i) => QuizQuestion(
      id: '$i',
      question: 'Soal $i',
      options: const ['A', 'B'],
      correctAnswerIndex: 0,
      hint: '',
      explanation: '',
    ),
  );
  return QuizSession(
    questions: questions,
    selectedAnswers: {
      for (var i = 0; i < correct; i++) i: 0,
    },
    isCompleted: true,
    topic: topic,
  );
}

class _FailingQuizNotifier extends QuizNotifier {
  int retryCalls = 0;

  void failWith(String message) {
    state = AsyncValue.error(message, StackTrace.current);
  }

  @override
  void retryLastQuiz() {
    retryCalls++;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizyuApp(),
      ),
    );

    expect(find.text('Belajar apa hari ini?'), findsOneWidget);
    expect(find.text('Riwayat Kuis'), findsOneWidget);
    expect(find.text('Belum ada riwayat'), findsOneWidget);
  });

  testWidgets('Tombol tema mengubah aplikasi ke mode gelap', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizyuApp(),
      ),
    );

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    // Palet gelap benar-benar dipakai, bukan sekadar nilai tema.
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xFF0B1020));
  });

  testWidgets('Kegagalan membuat kuis menampilkan pesan error',
      (tester) async {
    late _FailingQuizNotifier notifier;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quizProvider.overrideWith((ref) {
            notifier = _FailingQuizNotifier();
            return notifier;
          }),
        ],
        child: const QuizyuApp(),
      ),
    );

    notifier.failWith('[SYSTEM_ERROR] Layanan AI sedang tidak tersedia (503).');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Layanan AI sedang tidak tersedia (503).'),
        findsOneWidget);
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.backgroundColor, const Color(0xFFB91C1C));

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    expect(notifier.retryCalls, 1);
  });

  test('Riwayat menyimpan hasil terbaru lebih dulu dan dibatasi 20 entri',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Tunggu pemuatan awal selesai sebelum menulis.
    await Future<void>.delayed(Duration.zero);

    final notifier = container.read(historyProvider.notifier);
    for (var i = 0; i < 22; i++) {
      await notifier.add(_session(topic: 'Topik $i', correct: 3, total: 4));
    }

    final history = container.read(historyProvider);
    expect(history, hasLength(20));
    expect(history.first.topic, 'Topik 21');
    expect(history.last.topic, 'Topik 2');
    expect(history.first.accuracy, 75);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('quizyu_quiz_history'), isNotNull);

    await notifier.clear();
    expect(container.read(historyProvider), isEmpty);
    expect(prefs.getString('quizyu_quiz_history'), '[]');
  });

  test('Panduan belajar tersimpan per entri riwayat dan bertahan setelah dimuat',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);

    final notifier = container.read(historyProvider.notifier);
    await notifier.add(_session(topic: 'Flutter', correct: 1, total: 4));
    await notifier.add(_session(topic: 'Dart', correct: 3, total: 4));

    final target = container.read(historyProvider).last;
    expect(target.hasGuide, isFalse);
    expect(target.reviewQuestions, hasLength(3));

    await notifier.saveGuide(target.id, '# Panduan\nMateri salah.');

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('quizyu_quiz_history')!;
    final reloaded = ProviderContainer();
    addTearDown(reloaded.dispose);
    // Langganan dulu agar pemuatan awal benar-benar dijalankan.
    reloaded.read(historyProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final entries = reloaded.read(historyProvider);
    expect(raw, contains('Materi salah.'));
    expect(entries, hasLength(2));
    expect(entries.first.hasGuide, isFalse, reason: 'hanya entri target');
    expect(entries.last.markdown, '# Panduan\nMateri salah.');
    expect(entries.last.reviewQuestions, hasLength(3));
    expect(entries.last.reviewQuestions.first.question, 'Soal 1');
  });

  test('Panduan dashboard hanya menempel ke entri dengan topik yang sama',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);

    final notifier = container.read(historyProvider.notifier);
    await notifier.add(_session(topic: 'Dart', correct: 3, total: 4));

    await notifier.saveGuideForLatest('# Lain', topic: 'Kotlin');
    expect(container.read(historyProvider).first.hasGuide, isFalse);

    await notifier.saveGuideForLatest('# Dart', topic: 'Dart');
    expect(container.read(historyProvider).first.markdown, '# Dart');

    // Entri yang sudah punya panduan tidak ditimpa.
    await notifier.saveGuideForLatest('# Baru', topic: 'Dart');
    expect(container.read(historyProvider).first.markdown, '# Dart');
  });

  test('Entri riwayat format lama tanpa panduan tetap terbaca', () async {
    final entry = QuizHistoryEntry.fromJson(const {
      'topic': 'Lama',
      'correct': 2,
      'total': 5,
      'completedAt': '2024-01-02T03:04:05.000',
    });

    expect(entry.topic, 'Lama');
    expect(entry.accuracy, 40);
    expect(entry.markdown, isNull);
    expect(entry.hasGuide, isFalse);
    expect(entry.reviewQuestions, isEmpty);
  });

  testWidgets('Baris riwayat membuka panduan markdown milik kuis itu',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'quizyu_quiz_history': jsonEncode([
        {
          'id': 'a',
          'topic': 'Riverpod Dasar',
          'correct': 3,
          'total': 4,
          'completedAt': DateTime.now().toIso8601String(),
          'markdown': '# Panduan Belajar\n\nIsi materi kunci.',
        },
        {
          'id': 'b',
          'topic': 'Dart Async',
          'correct': 2,
          'total': 4,
          'completedAt': DateTime.now().toIso8601String(),
        },
      ]),
    });

    await tester.pumpWidget(const ProviderScope(child: QuizyuApp()));
    await tester.pumpAndSettle();

    expect(find.text('Riverpod Dasar'), findsOneWidget);
    // Hanya entri yang punya panduan menampilkan penanda.
    expect(find.text('Panduan'), findsOneWidget);

    await tester.tap(find.text('Riverpod Dasar'));
    await tester.pumpAndSettle();

    expect(find.text('Panduan Belajar'), findsOneWidget);
    expect(find.text('Isi materi kunci.'), findsOneWidget);
    expect(find.text('Selesai Membaca'), findsOneWidget);
  });

  test('Pilihan tema pengguna menang atas nilai tersimpan', () async {
    SharedPreferences.setMockInitialValues({'quizyu_theme_mode': 'dark'});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Ubah sebelum pemuatan awal selesai: pilihan eksplisit tidak boleh ditimpa.
    await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(themeModeProvider), ThemeMode.light);
  });
}
