import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/quiz_notifier.dart';
import '../../providers/settings_notifier.dart';
import '../../theme/app_palette.dart';

class QuizSettingsSheet extends ConsumerStatefulWidget {
  const QuizSettingsSheet({super.key});

  @override
  ConsumerState<QuizSettingsSheet> createState() => _QuizSettingsSheetState();
}

class _QuizSettingsSheetState extends ConsumerState<QuizSettingsSheet> {
  late String _focusArea;
  late int _questionCount;
  late String _difficulty;
  bool _isCustom = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _focusArea = settings.focusArea;
    _questionCount = settings.questionCount;
    _difficulty = settings.difficulty;
    _isCustom = _questionCount != 5 && _questionCount != 10 && _questionCount != 20;
  }

  void _submit() {
    // 1. Perbarui settings provider
    ref.read(settingsProvider.notifier).setFocusArea(_focusArea);
    ref.read(settingsProvider.notifier).setQuestionCount(_questionCount);
    ref.read(settingsProvider.notifier).setDifficulty(_difficulty);

    // 2. Ambil pengaturan yang telah diperbarui
    final updatedSettings = ref.read(settingsProvider);

    // 3. Picu pembuatan kuis lanjutan
    ref.read(quizProvider.notifier).startCustomQuiz(updatedSettings);

    // 4. Tutup lembar bawah (bottom sheet)
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 10,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: p.border, width: 1.5),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indikator pegangan seret
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Pengaturan Kuis Lanjutan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: p.textPrimary,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Bagian 1: Fokus Soal
            Text(
              '🎯 Fokus Soal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: p.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildSelectorTile(
                    label: 'Semua Topik',
                    subtitle: 'Set soal baru acak',
                    isSelected: _focusArea == 'Semua topik',
                    onTap: () => setState(() => _focusArea = 'Semua topik'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSelectorTile(
                    label: 'Peluang Perbaikan',
                    subtitle: 'Ulangi soal yang salah',
                    isSelected: _focusArea == 'Peluang perbaikan',
                    onTap: () => setState(() => _focusArea = 'Peluang perbaikan'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bagian 2: Jumlah Soal
            Text(
              '🔢 Jumlah Soal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: p.textMuted,
              ),
            ),
            Row(
              children: [
                ...[5, 10, 20].map((count) {
                  final isSelected = !_isCustom && _questionCount == count;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _questionCount = count;
                            _isCustom = false;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected ? p.primary : p.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? p.primary : p.border,
                              width: 1.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: p.primary.withValues(alpha: 0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? p.onPrimary : p.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isCustom = true;
                          if (_questionCount == 5 || _questionCount == 10 || _questionCount == 20) {
                            _questionCount = 15; // Setel nilai kustom bawaan menjadi 15
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 48,
                        decoration: BoxDecoration(
                          color: _isCustom ? p.primary : p.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isCustom ? p.primary : p.border,
                            width: 1.5,
                          ),
                          boxShadow: _isCustom
                              ? [
                                  BoxShadow(
                                    color: p.primary.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Custom',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _isCustom ? p.onPrimary : p.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isCustom) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: p.primary,
                        inactiveTrackColor: p.surfaceAlt,
                        thumbColor: p.primary,
                        overlayColor: p.primary.withValues(alpha: 0.12),
                        valueIndicatorColor: p.primary,
                        valueIndicatorTextStyle: TextStyle(
                          color: p.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: Slider(
                        value: _questionCount.clamp(3, 30).toDouble(),
                        min: 3,
                        max: 30,
                        divisions: 27,
                        label: '$_questionCount Soal',
                        onChanged: (val) {
                          setState(() {
                            _questionCount = val.round();
                          });
                        },
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.primarySoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.primary, width: 1.5),
                    ),
                    child: Text(
                      '$_questionCount',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: p.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),

            // Bagian 3: Tingkat Kesulitan
            Text(
              '⚡ Tingkat Kesulitan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: p.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: ['Mudah', 'Sedang', 'Sulit'].map((level) {
                final isSelected = _difficulty == level;
                Color levelColor = p.primary;
                if (level == 'Mudah') levelColor = p.success;
                if (level == 'Sulit') levelColor = p.error;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: GestureDetector(
                      onTap: () => setState(() => _difficulty = level),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? levelColor : p.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? levelColor : p.border,
                            width: 1.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: levelColor.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            level,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? p.onPrimary : p.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 36),

            // Tombol Kirim / Mulai
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(colors: p.brandGradient),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppPalette.onBrand,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _submit,
                child: const Text(
                  'Mulai Kuis Lanjutan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required String label,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? p.primarySoft : p.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? p.primary : p.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? p.primary : p.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? p.primary.withValues(alpha: 0.8) : p.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
