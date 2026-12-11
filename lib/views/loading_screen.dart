import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/quiz_notifier.dart';
import '../theme/app_palette.dart';

class GorgeousLoadingScreen extends ConsumerStatefulWidget {
  final String title;
  final List<String>? customMessages;
  final VoidCallback? onCancel;
  final bool isScaffold;

  const GorgeousLoadingScreen({
    super.key,
    this.title = 'Sabar Yaaa...',
    this.customMessages,
    this.onCancel,
    this.isScaffold = true,
  });

  @override
  ConsumerState<GorgeousLoadingScreen> createState() =>
      _GorgeousLoadingScreenState();
}

class _GorgeousLoadingScreenState extends ConsumerState<GorgeousLoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _messageIndex = 0;
  bool _showCancelButton = false;
  late final List<String> _loadingMessages;
  late Timer _timer;
  late Timer _cancelTimer;

  @override
  void initState() {
    super.initState();
    _loadingMessages =
        widget.customMessages ??
        [
          'Membangun koneksi dengan Gemini...',
          'Menganalisis topik Anda...',
          'Merakit System Prompt kuis...',
          'Membuat set pertanyaan interaktif...',
          'Menyusun petunjuk & pembahasan...',
          'Hampir selesai, memformat jawaban...',
        ];

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _timer = Timer.periodic(const Duration(milliseconds: 1800), (timer) {
      if (mounted) {
        setState(() {
          _messageIndex = (_messageIndex + 1) % _loadingMessages.length;
        });
      }
    });

    // Tampilkan tombol batal jika loading berlangsung lebih dari 60 detik (1 menit)
    _cancelTimer = Timer(const Duration(seconds: 60), () {
      if (mounted) {
        setState(() {
          _showCancelButton = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    _cancelTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    final content = Container(
      constraints: const BoxConstraints.expand(),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [
            p.heroGlow, // Cahaya lembut di bagian tengah
            p.background, // Warna latar di bagian tepi
          ],
          stops: [0.0, 0.8],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Kilau neon berputar luar
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _controller.value * 2.0 * 3.14159,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          p.primary,
                          theme.colorScheme.secondary,
                          p.primary.withValues(alpha: 0.1),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: p.primary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: p.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: p.border,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            // Teks loading utama berkilau
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: p.brandGradient,
              ).createShader(bounds),
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.onBrand,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Pesan berganti teranimasi
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: animation.drive(
                    Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ),
                  ),
                  child: child,
                ),
              ),
              child: Text(
                _loadingMessages[_messageIndex],
                key: ValueKey<int>(_messageIndex),
                style: TextStyle(
                  fontSize: 15,
                  color: p.textMuted, // Teks abu-abu muted
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            // Indikator titik loading kecil
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: p.primary.withValues(
                      alpha: 0.3 + (index * 0.2),
                    ),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
            if (_showCancelButton) ...[
              const SizedBox(height: 48),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.textSecondary,
                  backgroundColor: p.surface,
                  side: BorderSide(color: p.border, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                    widget.onCancel ??
                    () {
                      ref.read(quizProvider.notifier).resetQuiz();
                    },
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text(
                  'Batal & Kembali ke Beranda',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (!widget.isScaffold) {
      return content;
    }

    return Scaffold(backgroundColor: p.background, body: content);
  }
}
