import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';

void main() {
  testWidgets('starts with the Arabic Mushaf reader identity', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    expect(find.text('مصحف ممكن'), findsOneWidget);
    expect(find.text('مصحف المدينة · رواية حفص'), findsOneWidget);
  });
}
