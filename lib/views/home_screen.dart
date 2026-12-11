import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_history.dart';
import '../providers/history_notifier.dart';
import '../providers/quiz_notifier.dart';
import '../providers/settings_notifier.dart';
import '../providers/theme_notifier.dart';
import '../theme/app_palette.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showAllHistory = false;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submitQuery(String query) {
    if (query.trim().isEmpty) {
      final palette = context.palette;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: palette.onPrimary),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Harap masukkan topik kuis terlebih dahulu!'),
              ),
            ],
          ),
          backgroundColor: palette.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    final settings = ref.read(settingsProvider);

    int count = settings.questionCount;

    final numMatch1 = RegExp(
      r'(\d+)\s*(?:soal|pertanyaan|items?|buah)',
      caseSensitive: false,
    ).firstMatch(query);

    final numMatch2 = RegExp(
      r'(?:soal|pertanyaan|items?|buah)\s+.*?\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(query);

    final numMatch3 = RegExp(r'\b(\d+)\b').firstMatch(query);

    final String? foundNum =
        numMatch1?.group(1) ?? numMatch2?.group(1) ?? numMatch3?.group(1);

    if (foundNum != null) {
      final parsed = int.tryParse(foundNum);
      if (parsed != null && parsed >= 1 && parsed <= 30) {
        count = parsed;
      }
    }

    ref
        .read(quizProvider.notifier)
        .startQuiz(
          topic: query,
          count: count,
          difficulty: settings.difficulty,
          modelVersion: settings.modelVersion,
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final settings = ref.watch(settingsProvider);
    final history = ref.watch(historyProvider);

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1024;
    final isTablet = width >= 600;
    final double horizontalPadding = isDesktop ? 40 : 20;
    final double maxContentWidth = isDesktop ? 720 : 640;
    final double titleSize = isDesktop ? 44 : (isTablet ? 38 : 30);
    final double subtitleSize = isDesktop ? 17 : (isTablet ? 16 : 14.5);
    final double logoHeight = isDesktop ? 34 : 28;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: p.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [p.heroGlow, p.background],
            stops: const [0.0, 0.65],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(p, isDark: isDark, logoHeight: logoHeight),
                      SizedBox(height: isDesktop ? 56 : 36),
                      _buildHero(
                        p,
                        settings: settings,
                        titleSize: titleSize,
                        subtitleSize: subtitleSize,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                      ),
                      SizedBox(height: isDesktop ? 56 : 40),
                      _buildHistorySection(p, history),
                      const SizedBox(height: 32),
                      Text(
                        'Kuis dibuat otomatis oleh Gemini AI. Gunakan sebagai latihan, bukan patokan nilai.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: p.textFaint,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- HEADER

  Widget _buildHeader(
    AppPalette p, {
    required bool isDark,
    required double logoHeight,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Wordmark: glyph asli q + yu, diwarnai gradien merek agar terbaca di
        // mode terang maupun gelap.
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              LinearGradient(colors: p.brandGradient).createShader(bounds),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Image.asset(
                'assets/wordmark_yu.png',
                height: logoHeight,
                filterQuality: FilterQuality.high,
              ),
            ],
          ),
        ),
        Row(
          children: [
            _buildHeaderIconButton(
              p,
              icon: isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              tooltip: isDark ? 'Mode terang' : 'Mode gelap',
              onTap: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderIconButton(
    AppPalette p, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, size: 20, color: p.textSecondary),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ HERO

  Widget _buildHero(
    AppPalette p, {
    required dynamic settings,
    required double titleSize,
    required double subtitleSize,
    required bool isDesktop,
    required bool isTablet,
  }) {
    return Column(
      children: [
        
        SizedBox(height: isDesktop ? 26 : 20),
        Text(
          'Belajar apa hari ini?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
            letterSpacing: -1.2,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Tulis topik apa pun. QuizYu menyusun kuis interaktif plus panduan '
            'belajar dalam hitungan detik.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: subtitleSize,
              color: p.textMuted,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isDesktop ? 36 : 28),
        _buildSearchField(p, isTablet: isTablet),
        const SizedBox(height: 16),
        _buildModelSwitcher(p, settings),
        SizedBox(height: isDesktop ? 36 : 28),
        _buildTopicChips(p),
      ],
    );
  }

  Widget _buildSearchField(AppPalette p, {required bool isTablet}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        onSubmitted: _submitQuery,
        textInputAction: TextInputAction.search,
        cursorColor: p.primary,
        style: TextStyle(
          fontSize: isTablet ? 16 : 15,
          fontWeight: FontWeight.w500,
          color: p.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Misal: "Python Dasar 10 soal"',
          hintStyle: TextStyle(color: p.textFaint),
          fillColor: p.surface,
          filled: true,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: Icon(Icons.search_rounded, color: p.primary, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 48),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(7),
            child: GestureDetector(
              onTap: () => _submitQuery(_searchController.text),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: p.brandGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Buat Kuis',
                  style: TextStyle(
                    color: AppPalette.onBrand,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: p.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: p.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildModelSwitcher(AppPalette p, dynamic settings) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModelPill(
            p,
            label: 'Gemini Standard',
            isSelected: settings.modelVersion == 'Standard',
            icon: Icons.flash_on_rounded,
            onTap: () {
              ref.read(settingsProvider.notifier).setModelVersion('Standard');
            },
          ),
          const SizedBox(width: 4),
          _buildModelPill(
            p,
            label: 'Gemini Pro',
            isSelected: settings.modelVersion == 'Pro',
            icon: Icons.stars_rounded,
            onTap: () {
              final messenger = ScaffoldMessenger.of(context);
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(
                SnackBar(
                  content: const Text(
                    'Gemini Pro belum tersedia saat ini.',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  backgroundColor: p.textPrimary,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModelPill(
    AppPalette p, {
    required String label,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final Color fg = isSelected ? AppPalette.onBrand : p.textMuted;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: p.brandGradient)
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicChips(AppPalette p) {
    const topics = [
      '🧮 Matematika Dasar',
      '🌍 Logika Dasar',
      '💻 Pemrograman',
      '📖 Pseudocode',
      '⚗️ Data Base',
      '🧬 OOP',
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final topic in topics)
          _buildTopicChip(p, topic: topic, label: topic),
      ],
    );
  }

  Widget _buildTopicChip(
    AppPalette p, {
    required String topic,
    required String label,
  }) {
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: p.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          final cleanLabel = topic.replaceAll(RegExp(r'^\S+\s'), '');
          _searchController.text = cleanLabel;
          _submitQuery(cleanLabel);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: p.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------- RIWAYAT

  Widget _buildHistorySection(AppPalette p, List<QuizHistoryEntry> history) {
    final bool hasHistory = history.isNotEmpty;
    final visible = _showAllHistory ? history : history.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.history_rounded, size: 18, color: p.textMuted),
            const SizedBox(width: 8),
            Text(
              'Riwayat Kuis',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const Spacer(),
            if (hasHistory)
              TextButton(
                onPressed: _confirmClearHistory,
                style: TextButton.styleFrom(
                  foregroundColor: p.textMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Hapus'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (!hasHistory)
          _buildHistoryEmptyState(p)
        else ...[
          for (final entry in visible) ...[
            _buildHistoryRow(p, entry),
            const SizedBox(height: 8),
          ],
          if (history.length > 5)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    setState(() => _showAllHistory = !_showAllHistory),
                style: TextButton.styleFrom(
                  foregroundColor: p.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(
                  _showAllHistory
                      ? 'Tampilkan lebih sedikit'
                      : 'Lihat semua (${history.length})',
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildHistoryEmptyState(AppPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Icon(Icons.insights_rounded, size: 26, color: p.textFaint),
          const SizedBox(height: 10),
          Text(
            'Belum ada riwayat',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selesaikan satu kuis, hasilnya otomatis tersimpan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.5, color: p.textFaint),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(AppPalette p, QuizHistoryEntry entry) {
    final Color accent = entry.accuracy >= 80
        ? p.success
        : (entry.accuracy >= 50 ? p.warning : p.error);
    final Color accentSoft = entry.accuracy >= 80
        ? p.successSoft
        : (entry.accuracy >= 50 ? p.warningSoft : p.errorSoft);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              '${entry.accuracy}%',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.topic,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.correct} dari ${entry.total} soal benar',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatRelativeDate(entry.completedAt),
            style: TextStyle(fontSize: 11.5, color: p.textFaint),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearHistory() async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: p.surface,
        title: Text(
          'Hapus riwayat?',
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Semua riwayat kuis akan dihapus permanen dari perangkat ini.',
          style: TextStyle(color: p.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(foregroundColor: p.textMuted),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: p.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(historyProvider.notifier).clear();
      if (mounted) setState(() => _showAllHistory = false);
    }
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff <= 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    if (diff < 7) return '$diff hari lalu';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
