import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';
import 'package:momken_quran/screens/reader_tools.dart';

void main() {
  testWidgets('reader chrome is hidden until a tap and auto-hides after inactivity', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-top-controls'))).opacity,
      0,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-bottom-controls'))).opacity,
      0,
    );

    await tester.tapAt(const Offset(180, 350));
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-top-controls'))).opacity,
      1,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-bottom-controls'))).opacity,
      1,
    );

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-top-controls'))).opacity,
      0,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-bottom-controls'))).opacity,
      0,
    );
  });

  testWidgets('app remains Arabic RTL and has full-screen reader overlays', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'مصحف ممكن');
    expect(app.locale, const Locale('ar'));
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('reader-top-controls')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-bottom-controls')), findsOneWidget);
  });

  testWidgets('reader canvas is not inset by SafeArea', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());
    expect(find.byType(SafeArea), findsNothing);
  });

  testWidgets('settings allows the reader theme to be changed', (tester) async {
    var selected = ThemeMode.system;
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: selected,
        onThemeModeChanged: (mode) => selected = mode,
      ),
    ));

    await tester.tap(find.text('الوضع الداكن'));
    expect(selected, ThemeMode.dark);
  });

  testWidgets('search screen opens as a dedicated page', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReaderSearchScreen()));
    expect(find.text('البحث في القرآن الكريم'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
  });

  testWidgets('today sheet shows the current reading position', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) => ElevatedButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (_) => const ReaderTodaySheet(
              currentPage: 25,
              onContinue: _noop,
            ),
          ),
          child: const Text('open'),
        )),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('ورد اليوم'), findsOneWidget);
    expect(find.text('آخر صفحة مفتوحة: 25 من 604'), findsOneWidget);
  });
}

void _noop() {}
