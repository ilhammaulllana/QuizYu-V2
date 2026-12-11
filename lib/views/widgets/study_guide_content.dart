import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../theme/app_palette.dart';

/// Kartu panduan belajar (Markdown) dengan gaya seragam untuk layar analisis
/// maupun riwayat kuis.
class StudyGuideContent extends StatelessWidget {
  const StudyGuideContent({
    super.key,
    required this.markdown,
    this.onDone,
    this.doneLabel = 'Selesai Membaca',
  });

  final String markdown;
  final VoidCallback? onDone;
  final String doneLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Markdown(
                data: markdown,
                selectable: true,
                padding: const EdgeInsets.all(28),
                styleSheet: MarkdownStyleSheet(
                  p: TextStyle(
                    fontSize: 14,
                    height: 1.8,
                    color: p.textSecondary,
                  ),
                  h1: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                    height: 1.5,
                  ),
                  h2: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                    height: 1.6,
                  ),
                  h3: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.primary,
                    height: 1.6,
                  ),
                  strong: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                  listBullet: TextStyle(color: p.primary, fontSize: 15),
                  blockquoteDecoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border(
                      left: BorderSide(color: p.primary, width: 4),
                    ),
                  ),
                  blockquotePadding: const EdgeInsets.all(16),
                  blockquote: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: p.textSecondary,
                  ),
                  code: TextStyle(
                    color: p.error,
                    backgroundColor: p.errorSoft,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                  codeblockDecoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                  ),
                  horizontalRuleDecoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: p.border, width: 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onDone != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline, size: 19),
                  const SizedBox(width: 9),
                  Text(
                    doneLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
        ],
      ],
    );
  }
}
