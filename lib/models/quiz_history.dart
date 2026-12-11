import 'quiz_question.dart';

class QuizHistoryEntry {
  const QuizHistoryEntry({
    required this.id,
    required this.topic,
    required this.correct,
    required this.total,
    required this.completedAt,
    this.markdown,
    this.reviewQuestions = const [],
  });

  final String id;
  final String topic;
  final int correct;
  final int total;
  final DateTime completedAt;

  /// Panduan belajar (Markdown) untuk kuis ini, null bila belum dibuat.
  final String? markdown;

  /// Soal yang dijawab salah/dilewati, disimpan agar panduan bisa dibuat
  /// ulang dari riwayat tanpa menyimpan seluruh sesi kuis.
  final List<QuizQuestion> reviewQuestions;

  int get accuracy => total == 0 ? 0 : ((correct / total) * 100).round();

  bool get hasGuide => markdown != null && markdown!.trim().isNotEmpty;

  QuizHistoryEntry copyWith({String? markdown}) => QuizHistoryEntry(
        id: id,
        topic: topic,
        correct: correct,
        total: total,
        completedAt: completedAt,
        markdown: markdown ?? this.markdown,
        reviewQuestions: reviewQuestions,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'correct': correct,
        'total': total,
        'completedAt': completedAt.toIso8601String(),
        'markdown': markdown,
        'reviewQuestions': reviewQuestions.map((q) => q.toJson()).toList(),
      };

  factory QuizHistoryEntry.fromJson(Map<String, dynamic> json) {
    final completedAt =
        DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now();
    final rawReview = json['reviewQuestions'];
    final review = <QuizQuestion>[];
    if (rawReview is List) {
      for (final item in rawReview) {
        if (item is Map) {
          review.add(QuizQuestion.fromJson(
            Map<String, dynamic>.from(item),
            'hist_${review.length}',
            // Urutan opsi sudah diacak saat kuis dibuat; jangan diacak lagi.
            shuffleOptions: false,
          ));
        }
      }
    }

    return QuizHistoryEntry(
      id: (json['id'] as String?)?.trim().isNotEmpty == true
          ? json['id'] as String
          : completedAt.toIso8601String(),
      topic: (json['topic'] as String?)?.trim().isNotEmpty == true
          ? json['topic'] as String
          : 'Kuis tanpa topik',
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      completedAt: completedAt,
      markdown: (json['markdown'] as String?)?.trim().isNotEmpty == true
          ? json['markdown'] as String
          : null,
      reviewQuestions: review,
    );
  }
}
