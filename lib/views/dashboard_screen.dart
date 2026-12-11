import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/quiz_notifier.dart';
import '../providers/study_guide_notifier.dart';
import '../theme/app_palette.dart';
import 'widgets/quiz_settings_sheet.dart';
import 'study_guide_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final quizState = ref.watch(quizProvider);

    final session = quizState.value;

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final accuracy = session.accuracy;
    final correctCount = session.correctCount;
    final incorrectCount = session.incorrectCount;
    final skippedCount = session.skippedCount;
    final totalQuestions = session.totalQuestions;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // ============================================================
            // LEBAR RESPONSIF
            // ============================================================

            final screenWidth = constraints.maxWidth;

            final isMobile = screenWidth < 600;
            final isTablet = screenWidth >= 600 && screenWidth < 1000;

            // Maximum width content pada desktop.
            // Jadi konten tidak terlalu melebar ketika dibuka di Chrome.
            final contentMaxWidth = isMobile
                ? double.infinity
                : isTablet
                ? 760.0
                : 920.0;

            final horizontalPadding = isMobile ? 20.0 : 32.0;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentMaxWidth),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isMobile ? 24 : 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ==================================================
                      // HEADER
                      // ==================================================
                      _buildHeader(
                        context,
                        session.topic,
                        isMobile: isMobile,
                      ),

                      SizedBox(height: isMobile ? 28 : 36),

                      // ==================================================
                      // KARTU AKURASI
                      // ==================================================
                      _buildAccuracyCard(
                        context: context,
                        accuracy: accuracy,
                        correctCount: correctCount,
                        totalQuestions: totalQuestions,
                        isMobile: isMobile,
                      ),

                      SizedBox(height: isMobile ? 16 : 20),

                      // ==================================================
                      // STATISTIK
                      // ==================================================
                      _buildStatistics(
                        context: context,
                        correctCount: correctCount,
                        incorrectCount: incorrectCount,
                        skippedCount: skippedCount,
                        isMobile: isMobile,
                      ),

                      SizedBox(height: isMobile ? 32 : 40),

                      // ==================================================
                      // AKSI UTAMA
                      // ==================================================
                      _buildPrimaryButton(
                        context: context,
                        ref: ref,
                        session: session,
                        isMobile: isMobile,
                      ),

                      const SizedBox(height: 12),

                      // ==================================================
                      // AKSI SEKUNDER
                      // ==================================================
                      _buildSecondaryButton(
                        context: context,
                        isMobile: isMobile,
                      ),

                      SizedBox(height: isMobile ? 20 : 28),

                      // ==================================================
                      // KEMBALI KE BERANDA
                      // ==================================================
                      _buildHomeButton(context: context, ref: ref),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =========================================================================
  // HEADER
  // =========================================================================

  Widget _buildHeader(
    BuildContext context,
    String topic, {
    required bool isMobile,
  }) {
    final p = context.palette;

    return Column(
      children: [
        Text(
          'Kuis Selesai!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isMobile ? 26 : 30,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
            letterSpacing: -0.7,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          topic,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isMobile ? 15 : 16,
            color: p.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // ACCURACY CARD
  // =========================================================================

  Widget _buildAccuracyCard({
    required BuildContext context,
    required double accuracy,
    required int correctCount,
    required int totalQuestions,
    required bool isMobile,
  }) {
    final p = context.palette;

    final progressColor = accuracy >= 70
        ? p.success
        : accuracy >= 40
        ? p.warning
        : p.error;

    final gaugeSize = isMobile ? 140.0 : 155.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 32,
        vertical: isMobile ? 24 : 32,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // ================================================================
          // PROGRES MELINGKAR
          // ================================================================
          SizedBox(
            width: gaugeSize,
            height: gaugeSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: gaugeSize,
                  height: gaugeSize,
                  child: CircularProgressIndicator(
                    value: (accuracy / 100).clamp(0.0, 1.0),
                    strokeWidth: isMobile ? 11 : 13,
                    backgroundColor: p.border,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${accuracy.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: isMobile ? 30 : 34,
                        fontWeight: FontWeight.w900,
                        color: p.textPrimary,
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'Akurasi',
                      style: TextStyle(
                        fontSize: 12,
                        color: p.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ================================================================
          // SKOR AKHIR
          // ================================================================
          Text(
            'Skor Anda',
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              color: p.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            '$correctCount dari $totalQuestions benar',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 16 : 17,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // STATISTIK
  // =========================================================================

  Widget _buildStatistics({
    required BuildContext context,
    required int correctCount,
    required int incorrectCount,
    required int skippedCount,
    required bool isMobile,
  }) {
    final p = context.palette;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context: context,
            title: 'Benar',
            count: correctCount,
            color: p.success,
            icon: Icons.check_circle_outline_rounded,
            isMobile: isMobile,
          ),
        ),

        SizedBox(width: isMobile ? 8 : 12),

        Expanded(
          child: _buildStatCard(
            context: context,
            title: 'Salah',
            count: incorrectCount,
            color: p.error,
            icon: Icons.highlight_off_rounded,
            isMobile: isMobile,
          ),
        ),

        SizedBox(width: isMobile ? 8 : 12),

        Expanded(
          child: _buildStatCard(
            context: context,
            title: 'Dilewati',
            count: skippedCount,
            color: p.textMuted,
            icon: Icons.next_plan_outlined,
            isMobile: isMobile,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // KARTU STATISTIK
  // =========================================================================

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required int count,
    required Color color,
    required IconData icon,
    required bool isMobile,
  }) {
    final p = context.palette;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 14 : 18,
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: isMobile ? 20 : 22),

          const SizedBox(height: 7),

          Text(
            '$count',
            style: TextStyle(
              fontSize: isMobile ? 21 : 23,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isMobile ? 10 : 11,
              color: p.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TOMBOL UTAMA
  // =========================================================================

  Widget _buildPrimaryButton({
    required BuildContext context,
    required WidgetRef ref,
    required dynamic session,
    required bool isMobile,
  }) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: p.brandGradient),
        boxShadow: [
          BoxShadow(
            color: p.primary.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppPalette.onBrand,
          shadowColor: Colors.transparent,
          elevation: 0,
          minimumSize: const Size(double.infinity, 58),
          padding: EdgeInsets.symmetric(vertical: isMobile ? 17 : 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          ref.read(studyGuideProvider.notifier).generateGuide(session);

          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const StudyGuideScreen()),
          );
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Analisis Performa Saya',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // TOMBOL SEKUNDER
  // =========================================================================

  Widget _buildSecondaryButton({
    required BuildContext context,
    required bool isMobile,
  }) {
    final p = context.palette;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 58),
        side: BorderSide(
          color: p.primary.withValues(alpha: 0.35),
          width: 1.3,
        ),
        padding: EdgeInsets.symmetric(vertical: isMobile ? 17 : 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => const QuizSettingsSheet(),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.tune_rounded, size: 20, color: p.primary),

          const SizedBox(width: 10),

          Text(
            'Tambahkan Pertanyaan',
            style: TextStyle(
              fontSize: 15,
              color: p.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TOMBOL BERANDA
  // =========================================================================

  Widget _buildHomeButton({
    required BuildContext context,
    required WidgetRef ref,
  }) {
    final p = context.palette;

    return Center(
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: p.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        onPressed: () {
          ref.read(quizProvider.notifier).resetQuiz();
        },
        icon: const Icon(Icons.home_rounded, size: 18),
        label: const Text(
          'Kembali ke Beranda',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
