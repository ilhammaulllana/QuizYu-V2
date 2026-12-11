import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quizyu/theme/app_palette.dart';
import 'package:quizyu/views/loading_screen.dart';

ThemeData _theme() =>
    ThemeData(useMaterial3: true, extensions: [AppPalette.light]);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(360, 640),
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: MaterialApp(theme: _theme(), home: child),
      ),
    ),
  );
}

void main() {
  testWidgets('cancel button appears after 60s and fires onCancel', (t) async {
    var cancelled = 0;
    await _pump(
      t,
      GorgeousLoadingScreen(onCancel: () => cancelled++),
    );
    await t.pump(const Duration(seconds: 5));
    expect(find.text('Batal & Kembali ke Beranda'), findsNothing);
    await t.pump(const Duration(seconds: 56));
    expect(find.text('Batal & Kembali ke Beranda'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Batal & Kembali ke Beranda'));
    expect(cancelled, 1);
  });

  testWidgets('messages cycle', (t) async {
    await _pump(t, const GorgeousLoadingScreen());
    expect(find.text('Membangun koneksi dengan Gemini...'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1900));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Menganalisis topik Anda...'), findsOneWidget);
  });

  testWidgets('reduced motion renders static', (t) async {
    await _pump(t, const GorgeousLoadingScreen(), reduceMotion: true);
    await t.pump(const Duration(milliseconds: 500));
    expect(t.takeException(), isNull);
    expect(find.text('Sabar Yaaa...'), findsOneWidget);
  });

  testWidgets('embedded (isScaffold false) has no Scaffold', (t) async {
    await _pump(
      t,
      const Scaffold(body: GorgeousLoadingScreen(isScaffold: false)),
    );
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(Scaffold), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('tiny viewport does not overflow', (t) async {
    await _pump(
      t,
      const GorgeousLoadingScreen(),
      size: const Size(320, 480),
    );
    await t.pump(const Duration(seconds: 61));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Batal & Kembali ke Beranda'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('custom messages drive step count', (t) async {
    await _pump(
      t,
      const GorgeousLoadingScreen(customMessages: ['Satu', 'Dua']),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Satu'), findsOneWidget);
  });
}
