import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/quiz_notifier.dart';
import '../theme/app_palette.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  // ============================================================
  // KONFIRMASI KELUAR
  // ============================================================
  void _showExitConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        final p = context.palette;
        return AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: p.border, width: 1.5),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: p.warning),
              const SizedBox(width: 12),
              Text(
                'Keluar Kuis?',
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin keluar dari sesi kuis ini? '
            'Semua progres pengerjaan saat ini akan hilang.',
            style: TextStyle(color: p.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Batal',
                style: TextStyle(color: p.textMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.error,
                foregroundColor: p.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(quizProvider.notifier).resetQuiz();
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD UTAMA
  // ============================================================
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizProvider);
    final p = context.palette;

    final session = quizState.value;

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentQuestion = session.currentQuestion;

    if (currentQuestion == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final int questionIdx = session.currentIndex;
    final int totalQuestions = session.totalQuestions;

    final double progress = totalQuestions > 0
        ? (questionIdx + 1) / totalQuestions
        : 0;

    final bool isAnswered = session.selectedAnswers.containsKey(questionIdx);

    final selectedAnswerIndex = session.selectedAnswers[questionIdx];

    // ============================================================
    // BREAKPOINT RESPONSIF
    // ============================================================
    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;

        final bool isMobile = screenWidth < 600;
        final bool isTablet = screenWidth >= 600 && screenWidth < 1024;
        final bool isDesktop = screenWidth >= 1024;

        // Lebar maksimal area quiz di desktop.
        final double contentMaxWidth = isDesktop
            ? 900
            : isTablet
            ? 760
            : double.infinity;

        final double horizontalPadding = isMobile
            ? 16
            : isTablet
            ? 24
            : 32;

        final double verticalPadding = isMobile ? 16 : 24;

        return Scaffold(
          backgroundColor: p.background,

          // ======================================================
          // BILAH APLIKASI (APP BAR)
          // ======================================================
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(isMobile ? 70 : 78),
            child: Container(
              color: p.surface,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 16 : 32,
                            ),
                            child: Row(
                              children: [
                                // Tombol keluar
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 40,
                                    minHeight: 40,
                                  ),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: p.textPrimary,
                                  ),
                                  onPressed: () =>
                                      _showExitConfirmation(context, ref),
                                ),

                                SizedBox(width: isMobile ? 8 : 12),

                                // Informasi kuis
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        session.topic,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: isMobile ? 13 : 14,
                                          fontWeight: FontWeight.bold,
                                          color: p.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Soal ${questionIdx + 1} dari $totalQuestions',
                                        style: TextStyle(
                                          fontSize: isMobile ? 11 : 12,
                                          color: p.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Bilah progres mengikuti lebar konten
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 32,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: p.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                p.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),

          // ======================================================
          // BAGIAN UTAMA (BODY)
          // ======================================================
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ======================================
                          // KARTU SOAL
                          // ======================================
                          Container(
                            padding: EdgeInsets.all(isMobile ? 18 : 24),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(
                                isMobile ? 16 : 20,
                              ),
                              border: Border.all(
                                color: p.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: p.shadow,
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              currentQuestion.question,
                              style: TextStyle(
                                fontSize: isMobile ? 17 : 19,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                                height: 1.5,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),

                          SizedBox(height: isMobile ? 14 : 18),

                          // ======================================
                          // PETUNJUK
                          // ======================================
                          HintAccordion(hintText: currentQuestion.hint),

                          SizedBox(height: isMobile ? 20 : 28),

                          // ======================================
                          // PILIHAN JAWABAN
                          // ======================================
                          ...List.generate(currentQuestion.options.length, (
                            index,
                          ) {
                            final optionText = currentQuestion.options[index];

                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: isMobile ? 10 : 12,
                              ),
                              child: _buildOptionCard(
                                context: context,
                                ref: ref,
                                index: index,
                                optionText: optionText,
                                correctIndex:
                                    currentQuestion.correctAnswerIndex,
                                isAnswered: isAnswered,
                                isSelected: selectedAnswerIndex == index,
                                isMobile: isMobile,
                              ),
                            );
                          }),

                          // ======================================
                          // PENJELASAN
                          // ======================================
                          if (isAnswered) ...[
                            SizedBox(height: isMobile ? 8 : 12),
                            AnimatedOpacity(
                              opacity: 1.0,
                              duration: const Duration(milliseconds: 350),
                              child: Container(
                                padding: EdgeInsets.all(isMobile ? 16 : 20),
                                decoration: BoxDecoration(
                                  color: p.successSoft,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: p.successBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.lightbulb_outline_rounded,
                                          color: p.success,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Penjelasan Gemini',
                                          style: TextStyle(
                                            fontSize: isMobile ? 14 : 15,
                                            fontWeight: FontWeight.bold,
                                            color: p.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      currentQuestion.explanation,
                                      style: TextStyle(
                                        fontSize: isMobile ? 13 : 14,
                                        color: p.textPrimary,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          // Ruang ekstra sebelum bilah bawah.
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ==================================================
              // BILAH KONTROL BAWAH
              // ==================================================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: isMobile ? 12 : 16,
                ),
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border(
                    top: BorderSide(color: p.border, width: 1.5),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: SizedBox(
                        width: double.infinity,
                        child: _buildBottomButton(
                          context: context,
                          ref: ref,
                          isAnswered: isAnswered,
                          questionIdx: questionIdx,
                          totalQuestions: totalQuestions,
                          isMobile: isMobile,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // TOMBOL BAWAH
  // ============================================================
  Widget _buildBottomButton({
    required BuildContext context,
    required WidgetRef ref,
    required bool isAnswered,
    required int questionIdx,
    required int totalQuestions,
    required bool isMobile,
  }) {
    final p = context.palette;

    final Widget primaryAction = isAnswered
        ? ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            onPressed: () {
              ref.read(quizProvider.notifier).nextQuestion();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  questionIdx == totalQuestions - 1
                      ? 'Lihat Hasil'
                      : 'Soal Berikutnya',
                  style: TextStyle(
                    fontSize: isMobile ? 15 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  questionIdx == totalQuestions - 1
                      ? Icons.analytics_rounded
                      : Icons.arrow_forward_rounded,
                  size: 18,
                ),
              ],
            ),
          )
        : OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: p.border, width: 1.5),
              padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              ref.read(quizProvider.notifier).skipQuestion();
              ref.read(quizProvider.notifier).nextQuestion();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Lewati Soal',
                  style: TextStyle(
                    fontSize: isMobile ? 15 : 16,
                    color: p.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.skip_next_rounded,
                  color: p.textSecondary,
                  size: 18,
                ),
              ],
            ),
          );

    // Soal pertama tidak punya tujuan "sebelumnya".
    if (questionIdx == 0) return primaryAction;

    return Row(
      children: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: p.border, width: 1.5),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 18,
              vertical: isMobile ? 14 : 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {
            ref.read(quizProvider.notifier).previousQuestion();
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back_rounded,
                color: p.textSecondary,
                size: 18,
              ),
              if (!isMobile) ...[
                const SizedBox(width: 8),
                Text(
                  'Sebelumnya',
                  style: TextStyle(
                    fontSize: 16,
                    color: p.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: primaryAction),
      ],
    );
  }

  // ============================================================
  // KARTU OPSI JAWABAN
  // ============================================================
  Widget _buildOptionCard({
    required BuildContext context,
    required WidgetRef ref,
    required int index,
    required String optionText,
    required int correctIndex,
    required bool isAnswered,
    required bool isSelected,
    required bool isMobile,
  }) {
    final p = context.palette;

    final letter = String.fromCharCode(65 + index);

    Color cardBgColor = p.surface;
    Color borderColor = p.border;
    Color letterBgColor = p.surfaceAlt;
    Color letterTextColor = p.textMuted;

    Widget suffixIcon = const SizedBox.shrink();

    // ==========================================================
    // STATUS JAWABAN
    // ==========================================================
    if (isAnswered) {
      if (index == correctIndex) {
        cardBgColor = p.successSoft;
        borderColor = p.success;
        letterBgColor = p.success;
        letterTextColor = p.onPrimary;

        suffixIcon = Icon(
          Icons.check_circle_rounded,
          color: p.success,
        );
      } else if (isSelected) {
        cardBgColor = p.errorSoft;
        borderColor = p.error;
        letterBgColor = p.error;
        letterTextColor = p.onPrimary;

        suffixIcon = Icon(Icons.cancel_rounded, color: p.error);
      }
    } else if (isSelected) {
      borderColor = p.primary;
    }

    // ==========================================================
    // KARTU OPSI
    // ==========================================================
    return GestureDetector(
      onTap: isAnswered
          ? null
          : () {
              ref.read(quizProvider.notifier).answerQuestion(index);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 14 : 18,
          vertical: isMobile ? 13 : 15,
        ),
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: p.shadow,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ==================================================
            // HURUF OPSI
            // ==================================================
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isMobile ? 32 : 36,
              height: isMobile ? 32 : 36,
              decoration: BoxDecoration(
                color: letterBgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: letterTextColor,
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ),
            ),

            SizedBox(width: isMobile ? 12 : 16),

            // ==================================================
            // TEKS OPSI
            // ==================================================
            Expanded(
              child: Text(
                optionText,
                style: TextStyle(
                  fontSize: isMobile ? 14 : 15,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isAnswered && index != correctIndex && !isSelected
                      ? p.textFaint
                      : p.textPrimary,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // ==================================================
            // IKON STATUS
            // ==================================================
            suffixIcon,
          ],
        ),
      ),
    );
  }
}

// ===============================================================
// AKORDION PETUNJUK
// ===============================================================
class HintAccordion extends StatefulWidget {
  final String hintText;

  const HintAccordion({super.key, required this.hintText});

  @override
  State<HintAccordion> createState() => _HintAccordionState();
}

class _HintAccordionState extends State<HintAccordion>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isExpanded
              ? p.primary.withValues(alpha: 0.4)
              : p.border,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // ====================================================
            // HEADER PETUNJUK
            // ====================================================
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.help_outline_rounded,
                      size: 18,
                      color: _isExpanded ? p.primary : p.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tampilkan Petunjuk',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: _isExpanded ? p.primary : p.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ====================================================
            // KONTEN PETUNJUK
            // ====================================================
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.hintText,
                    style: TextStyle(
                      fontSize: 13,
                      color: p.textSecondary,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 250),
            ),
          ],
        ),
      ),
    );
  }
}
