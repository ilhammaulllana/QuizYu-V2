import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_history.dart';
import '../providers/history_notifier.dart';
import '../providers/quiz_notifier.dart';
import '../providers/study_guide_notifier.dart';
import '../services/api_service.dart';
import '../theme/app_palette.dart';
import 'loading_screen.dart';
import 'widgets/study_guide_content.dart';

class StudyGuideScreen extends ConsumerStatefulWidget {
  const StudyGuideScreen({super.key, this.entry});

  /// Bila diisi, layar menampilkan panduan milik entri riwayat tersebut
  /// (memakai cache Markdown, atau membuat baru dari soal yang salah).
  final QuizHistoryEntry? entry;

  @override
  ConsumerState<StudyGuideScreen> createState() => _StudyGuideScreenState();
}

class _StudyGuideScreenState extends ConsumerState<StudyGuideScreen> {
  AsyncValue<String?>? _localGuide;

  bool get _fromHistory => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry == null) return;
    if (entry.hasGuide) {
      _localGuide = AsyncValue.data(entry.markdown);
    } else {
      _localGuide = const AsyncValue.loading();
      _generateForEntry();
    }
  }

  Future<void> _generateForEntry() async {
    final entry = widget.entry!;
    setState(() => _localGuide = const AsyncValue.loading());
    try {
      final markdown = await ApiService().generateStudyGuide(
        topic: entry.topic,
        incorrectQuestions:
            entry.reviewQuestions.map((q) => q.toJson()).toList(),
      );
      if (!mounted) return;
      setState(() => _localGuide = AsyncValue.data(markdown));
      await ref.read(historyProvider.notifier).saveGuide(entry.id, markdown);
    } catch (e, stack) {
      if (!mounted) return;
      final message = e.toString().replaceAll('Exception: ', '');
      setState(() => _localGuide = AsyncValue.error(message, stack));
    }
  }

  /// Simpan panduan ke entri riwayat yang sesuai dengan topik sesi.
  void _persistGuide(String? markdown) {
    if (markdown == null || markdown.trim().isEmpty) return;
    final session = ref.read(quizProvider).valueOrNull;
    if (session == null) return;
    ref.read(historyProvider.notifier).saveGuideForLatest(
          markdown,
          topic: session.topic,
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (!_fromHistory) {
      // Panduan yang dibuat dari dashboard ikut disimpan ke riwayat. Bisa sudah
      // selesai sebelum layar ini dibuka, jadi periksa nilai awal juga.
      ref.listen(studyGuideProvider, (previous, next) {
        _persistGuide(next.valueOrNull);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _persistGuide(ref.read(studyGuideProvider).valueOrNull);
      });
    }
    final guideState =
        _fromHistory ? _localGuide! : ref.watch(studyGuideProvider);

    return Scaffold(
      backgroundColor: p.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.heroGlow, p.surface, p.background],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER / BAGIAN ATAS
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'QuizYu',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: p.primary,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: p.primary,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: p.primary.withValues(alpha: 0.25),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: p.onPrimary,
                        size: 23,
                      ),
                    ),
                  ],
                ),
              ),

              // KONTEN UTAMA
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          if (_fromHistory) ...[
                            _topicLabel(p, widget.entry!),
                            const SizedBox(height: 12),
                          ],
                          Expanded(
                            child: guideState.when(
                              data: (markdownText) {
                                if (markdownText == null ||
                                    markdownText.isEmpty) {
                                  return _emptyState(p);
                                }
                                return StudyGuideContent(
                                  markdown: markdownText,
                                  onDone: () => Navigator.pop(context),
                                );
                              },

                              // SEDANG MEMUAT (LOADING)
                              loading: () => const GorgeousLoadingScreen(
                                title: 'Sabar Yaaa...',
                                customMessages: [
                                  'Menganalisis hasil jawaban Anda...',
                                  'Mengidentifikasi konsep & materi kunci...',
                                  'Menyusun pembahasan & petunjuk...',
                                  'Merakit rekomendasi strategi belajar...',
                                  'Hampir selesai, memformat analisis...',
                                ],
                                isScaffold: false,
                              ),

                              // KONDISI ERROR
                              error: (error, stack) =>
                                  _buildError(p, error),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topicLabel(AppPalette p, QuizHistoryEntry entry) {
    return Row(
      children: [
        Icon(Icons.history_rounded, size: 16, color: p.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            entry.topic,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${entry.correct}/${entry.total} benar',
          style: TextStyle(fontSize: 12, color: p.textFaint),
        ),
      ],
    );
  }

  Widget _buildError(AppPalette p, Object error) {
    final rawMsg = error.toString().replaceAll('Exception: ', '');

    final isOffline = rawMsg.contains('[OFFLINE]') ||
        rawMsg.toLowerCase().contains('tidak ada koneksi') ||
        rawMsg.toLowerCase().contains('periksa jaringan') ||
        rawMsg.toLowerCase().contains('jaringan terputus');

    final isQuota = !isOffline &&
        (rawMsg.contains('[QUOTA_EXCEEDED]') ||
            rawMsg.toLowerCase().contains('rate limit') ||
            rawMsg.toLowerCase().contains('429') ||
            rawMsg.toLowerCase().contains('kuota'));

    final displayMsg = rawMsg
        .replaceAll('[OFFLINE] ', '')
        .replaceAll('[QUOTA_EXCEEDED] ', '')
        .replaceAll('[SYSTEM_ERROR] ', '');

    final accentColor = isOffline
        ? p.warning
        : isQuota
            ? p.primary
            : p.error;

    final titleText = isOffline
        ? 'Koneksi Internet Terputus'
        : isQuota
            ? 'Kuota Gemini AI Terlampaui'
            : 'Gagal Memuat Analisis';

    final iconData = isOffline
        ? Icons.wifi_off_rounded
        : isQuota
            ? Icons.hourglass_top_rounded
            : Icons.error_outline_rounded;

    return _errorState(
      p: p,
      title: titleText,
      message: displayMsg,
      color: accentColor,
      icon: iconData,
      onRetry: () {
        if (_fromHistory) {
          _generateForEntry();
          return;
        }
        final session = ref.read(quizProvider).valueOrNull;
        if (session != null) {
          ref.read(studyGuideProvider.notifier).generateGuide(session);
        }
      },
    );
  }

  Widget _emptyState(AppPalette p) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 55, color: p.primary),
          const SizedBox(height: 15),
          Text(
            'Belum ada panduan belajar',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Selesaikan kuis lalu buka analisis performa.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: p.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _errorState({
    required AppPalette p,
    required String title,
    required String message,
    required Color color,
    required IconData icon,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                color: p.shadow,
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.6,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: p.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 19),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
