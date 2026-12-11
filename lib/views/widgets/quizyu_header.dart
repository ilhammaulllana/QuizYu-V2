import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/theme_notifier.dart';
import '../../theme/app_palette.dart';

/// Header merek bersama (home & panduan belajar).
///
/// Wordmark asli `q + yu` diwarnai gradien merek agar terbaca di mode terang
/// maupun gelap, plus tombol ganti tema di kanan.
class QuizYuHeader extends ConsumerWidget {
  const QuizYuHeader({super.key, this.logoHeight = 28, this.leading});

  final double logoHeight;

  /// Aksi kiri opsional, mis. tombol kembali pada layar yang di-push.
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) =>
                  LinearGradient(colors: p.brandGradient).createShader(bounds),
              child: Image.asset(
                'assets/wordmark_yu.png',
                height: logoHeight,
                filterQuality: FilterQuality.high,
              ),
            ),
          ],
        ),
        Tooltip(
          message: isDark ? 'Mode terang' : 'Mode gelap',
          child: Material(
            color: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: p.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ref.read(themeModeProvider.notifier).toggle(),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 20,
                  color: p.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
