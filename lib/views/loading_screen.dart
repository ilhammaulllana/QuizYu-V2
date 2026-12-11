import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/quiz_notifier.dart';
import '../theme/app_palette.dart';

/// Layar tunggu utama: cincin merek berputar mengelilingi wordmark, bilah
/// progres sweep, dan pesan tahapan yang berganti.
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
  static const _messages = [
    'Membangun koneksi dengan Gemini...',
    'Menganalisis topik Anda...',
    'Merakit System Prompt kuis...',
    'Membuat set pertanyaan interaktif...',
    'Menyusun petunjuk & pembahasan...',
    'Hampir selesai, memformat jawaban...',
  ];

  late final AnimationController _controller;
  late final List<String> _loadingMessages;
  late final Timer _messageTimer;
  late final Timer _cancelTimer;

  int _messageIndex = 0;
  bool _showCancelButton = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _loadingMessages = widget.customMessages ?? _messages;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2600),
      vsync: this,
    )..repeat();

    _messageTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (!mounted) return;
      setState(() {
        _messageIndex = (_messageIndex + 1) % _loadingMessages.length;
      });
    });

    // Tombol batal muncul setelah 20 detik agar permintaan lambat tetap bisa
    // dibatalkan tanpa mengganggu alur normal. Jangan lebih lama: di web
    // pengguna tidak punya tombol back browser untuk keluar dari layar ini.
    _cancelTimer = Timer(const Duration(seconds: 20), () {
      if (!mounted) return;
      setState(() => _showCancelButton = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce == _reduceMotion) return;
    _reduceMotion = reduce;
    if (reduce) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _messageTimer.cancel();
    _cancelTimer.cancel();
    super.dispose();
  }

  void _cancel() {
    final onCancel = widget.onCancel;
    if (onCancel != null) {
      onCancel();
    } else {
      ref.read(quizProvider.notifier).resetQuiz();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final content = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.1,
          colors: [p.heroGlow, p.background],
          stops: const [0.0, 0.7],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Harus bisa di-scroll: di jendela pendek (mis. browser landscape)
          // tombol batal berada di bawah lipatan, dan tanpa scroll pengguna
          // tidak punya jalan keluar sama sekali.
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    : 0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildOrbit(p),
                        const SizedBox(height: 30),
                        Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildMessage(p),
                        const SizedBox(height: 28),
                        _buildProgressBar(p),
                        const SizedBox(height: 18),
                        _buildStepDots(p),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: _showCancelButton
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 36),
                                  child: _buildCancelButton(p),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    if (!widget.isScaffold) {
      return content;
    }

    return Scaffold(backgroundColor: p.background, body: content);
  }

  // ------------------------------------------------------------- VISUALS

  /// Cincin gradien berputar + glow bernapas, dengan wordmark di tengahnya.
  Widget _buildOrbit(AppPalette p) {
    return SizedBox(
      width: 136,
      height: 136,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final breath = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
          return Stack(
            alignment: Alignment.center,
            children: [
              // Glow bernapas: gradien radial, bukan boxShadow, agar tepinya
              // benar-benar melebur (bayangan kotak tetap solid di tengah).
              Container(
                width: 132 + breath * 16,
                height: 132 + breath * 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      p.primary.withValues(alpha: 0.16 + breath * 0.10),
                      p.primary.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
              // Cincin statis sebagai jalur.
              CustomPaint(
                size: const Size.square(136),
                painter: _OrbitPainter(
                  track: p.border,
                  start: p.brandStart,
                  end: p.brandEnd,
                ),
              ),
              // Busur gradien yang berputar.
              Transform.rotate(
                angle: t * 2 * math.pi,
                child: CustomPaint(
                  size: const Size.square(136),
                  painter: _OrbitPainter(
                    track: Colors.transparent,
                    start: p.brandStart,
                    end: p.brandEnd,
                    arcSweep: math.pi * 0.85,
                  ),
                ),
              ),
              // Inti: wordmark berwarna gradien merek.
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) =>
                    LinearGradient(colors: p.brandGradient).createShader(bounds),
                child: Image.asset(
                  'assets/wordmark_yu.png',
                  height: 26,
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'quizyu',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessage(AppPalette p) {
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(
              Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ),
            ),
            child: child,
          ),
        ),
        child: Text(
          _loadingMessages[_messageIndex],
          key: ValueKey<int>(_messageIndex),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: p.textMuted,
          ),
        ),
      ),
    );
  }

  /// Bilah progres tak tentu: satu sapuan gradien merek yang berjalan.
  Widget _buildProgressBar(AppPalette p) {
    return Semantics(
      label: 'Memuat',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 220,
          height: 4,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final trackWidth = constraints.maxWidth;
                  final barWidth = trackWidth * 0.42;
                  final left = (trackWidth + barWidth) * _controller.value -
                      barWidth;
                  return Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: p.surfaceAlt)),
                      Positioned(
                        left: left,
                        top: 0,
                        bottom: 0,
                        width: barWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                p.brandStart.withValues(alpha: 0),
                                p.brandStart,
                                p.brandEnd,
                                p.brandEnd.withValues(alpha: 0),
                              ],
                              stops: const [0.0, 0.25, 0.75, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// Titik tahapan: pil memanjang menandai langkah aktif.
  Widget _buildStepDots(AppPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_loadingMessages.length, (index) {
        final isActive = index == _messageIndex;
        final isDone = index < _messageIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? p.primary
                : isDone
                    ? p.primary.withValues(alpha: 0.55)
                    : p.border,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }

  Widget _buildCancelButton(AppPalette p) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.textSecondary,
        backgroundColor: p.surface,
        side: BorderSide(color: p.border, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: _cancel,
      icon: const Icon(Icons.close_rounded, size: 18),
      label: const Text(
        'Batal & Kembali ke Beranda',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Cincin tipis bergradien. `arcSweep` = 0 berarti hanya jalur penuh.
class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.track,
    required this.start,
    required this.end,
    this.arcSweep = 0,
  });

  final Color track;
  final Color start;
  final Color end;
  final double arcSweep;

  static const double _stroke = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - _stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (track != Colors.transparent) {
      canvas.drawCircle(center, radius, paint..color = track);
    }

    if (arcSweep <= 0) return;

    // Stops dipetakan ke fraksi busur (SweepGradient selalu 360°), supaya
    // ekor busur benar-benar memudar dan kepala tetap pekat.
    final fraction = arcSweep / (2 * math.pi);
    paint.shader = SweepGradient(
      colors: [start.withValues(alpha: 0), start, end],
      stops: [0.0, fraction * 0.55, fraction],
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, arcSweep, false, paint);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.track != track ||
      old.start != start ||
      old.end != end ||
      old.arcSweep != arcSweep;
}
