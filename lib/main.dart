import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'providers/theme_notifier.dart';
import 'views/main_navigation_wrapper.dart';

void main() {
  runApp(const ProviderScope(child: QuizyuApp()));
}

class QuizyuApp extends ConsumerWidget {
  const QuizyuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'quizyu - AI Smart Quiz',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const MainNavigationWrapper(),
    );
  }
}
