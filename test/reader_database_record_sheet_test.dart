import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/screens/reader_database_record_sheet.dart';
import 'package:momken_quran/theme/momken_quran_theme.dart';

void main() {
  testWidgets('database record sheet renders every supplied field and section', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: MomkenQuranTheme.light(),
      home: Scaffold(
        body: ReaderDatabaseRecordSheet(
          record: ReaderDatabaseRecord(
            category: 'بيانات صرفية',
            title: 'الأصل',
            subtitle: 'الكلمة 1:1:1',
            description: 'الصيغة المعجمية كما وردت في قاعدة البيانات.',
            fields: const [
              ReaderDatabaseRecordField(label: 'الأصل', value: 'اسم'),
              ReaderDatabaseRecordField(label: 'الجذر', value: 'س م و'),
            ],
            sections: const [
              ReaderDatabaseRecordSection(
                title: 'المصدر',
                items: ['word-lemma.db'],
              ),
            ],
          ),
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('database-record-title')), findsOneWidget);
    expect(find.text('بيانات صرفية'), findsOneWidget);
    expect(find.text('الصيغة المعجمية كما وردت في قاعدة البيانات.'), findsOneWidget);
    expect(find.text('س م و'), findsOneWidget);
    expect(find.text('word-lemma.db'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('database record sheet adapts to dark theme and long content', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: MomkenQuranTheme.dark(),
      home: Scaffold(
        body: ReaderDatabaseRecordSheet(
          record: ReaderDatabaseRecord(
            category: 'موضوع قرآني',
            title: 'التقوى',
            fields: const [
              ReaderDatabaseRecordField(label: 'النطاق', value: '2:1–2:5'),
            ],
            description: List.filled(80, 'وصف طويل').join(' '),
          ),
        ),
      ),
    ));

    expect(find.text('التقوى'), findsOneWidget);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
