import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';

void main() {
  testWidgets('uses an immersive full-screen RTL Mushaf reader', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'مصحف ممكن');

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Directionality &&
            widget.textDirection == TextDirection.rtl,
      ),
      findsWidgets,
    );

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(BottomAppBar), findsNothing);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });
}
