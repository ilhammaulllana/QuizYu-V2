import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_history.dart';
import '../models/quiz_session.dart';

const _historyKey = 'quizyu_quiz_history';
const _historyLimit = 20;

class HistoryNotifier extends StateNotifier<List<QuizHistoryEntry>> {
  HistoryNotifier() : super(const []) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (!mounted || raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = decoded
          .whereType<Map<String, dynamic>>()
          .map(QuizHistoryEntry.fromJson)
          .toList(growable: false);
    } catch (_) {
      // Data rusak/format lama: abaikan daripada membuat aplikasi gagal dibuka.
    }
  }

  Future<void> add(QuizSession session) async {
    final completedAt = DateTime.now();
    final entry = QuizHistoryEntry(
      id: '${completedAt.microsecondsSinceEpoch}',
      topic: session.topic,
      correct: session.correctCount,
      total: session.totalQuestions,
      completedAt: completedAt,
      reviewQuestions: session.questionsToReview,
    );
    state = [entry, ...state].take(_historyLimit).toList(growable: false);
    await _persist();
  }

  /// Menyimpan panduan belajar (Markdown) untuk entri riwayat tertentu.
  Future<void> saveGuide(String id, String markdown) async {
    if (markdown.trim().isEmpty) return;
    var changed = false;
    final updated = state.map((entry) {
      if (entry.id != id) return entry;
      changed = true;
      return entry.copyWith(markdown: markdown);
    }).toList(growable: false);
    if (!changed) return;
    state = updated;
    await _persist();
  }

  /// Menyimpan panduan untuk entri terbaru bila topiknya cocok dan entri itu
  /// belum punya panduan.
  Future<void> saveGuideForLatest(String markdown, {String? topic}) async {
    if (markdown.trim().isEmpty || state.isEmpty) return;
    final latest = state.first;
    if (latest.hasGuide) return;
    if (topic != null && latest.topic != topic) return;
    await saveGuide(latest.id, markdown);
  }

  Future<void> clear() async {
    state = const [];
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<QuizHistoryEntry>>((ref) {
  return HistoryNotifier();
});
