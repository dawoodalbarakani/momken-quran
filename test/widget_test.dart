import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';

void main() {
  testWidgets('reader chrome is hidden until a tap and auto-hides after inactivity', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final top = tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('reader-top-controls')),
    );
    final bottom = tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey('reader-bottom-controls')),
    );
    expect(top.opacity, 0);
    expect(bottom.opacity, 0);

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

  testWidgets('app remains Arabic RTL and exposes the Mushaf settings and navigation', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'مصحف ممكن');
    expect(app.locale, const Locale('ar'));
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('reader-top-controls')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-bottom-controls')), findsOneWidget);
  });
}
