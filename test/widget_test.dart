import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';

void main() {
  testWidgets('matches the Ayah-style RTL Mushaf reader chrome', (tester) async {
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
    expect(find.byTooltip('الإعدادات'), findsOneWidget);
    expect(find.byTooltip('بحث'), findsOneWidget);
    expect(find.byTooltip('التجويد'), findsOneWidget);
    expect(find.byTooltip('نسخ التحديد'), findsOneWidget);
    expect(find.byTooltip('القائمة'), findsOneWidget);
    expect(find.text('علي جابر'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });
}
