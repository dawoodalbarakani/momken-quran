import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/screens/reader_word_details_sheet.dart';
import 'package:momken_quran/screens/reader_database_record_sheet.dart';
import 'package:momken_quran/theme/momken_quran_theme.dart';

void main() {
  testWidgets('word details sheet follows the lexical reference hierarchy', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: MomkenQuranTheme.light(),
      home: Scaffold(
        body: ReaderWordDetailsSheet(
          wordText: 'أَنْفُسَكُمْ',
          surahName: 'البقرة',
          ayahNumber: 44,
          wordNumber: 5,
          lexicalDetails: const ReaderWordLexicalDetails(
            meaning: 'yourselves',
            transliteration: 'anfusakum',
            lemma: 'نَفْس',
            root: 'ن ف س',
            stem: 'أَنْفُسَ',
            partOfSpeech: 'اسم',
            grammar: 'جمع مؤنث • منصوب • ضمير',
            segments: [
              ReaderWordSegment(text: 'أَنْفُسَ', description: 'جمع مؤنث • منصوب'),
              ReaderWordSegment(text: 'كُمْ', description: 'ضمير • لاحقة'),
            ],
          ),
          onClose: () {},
          onCopyWord: () {},
          onCopyAyah: () {},
          onSearchWord: () {},
          onSearchRoot: () {},
        ),
      ),
    ));

    expect(find.text('المعنى اللفظي'), findsOneWidget);
    expect(find.text('yourselves'), findsOneWidget);
    expect(find.text('anfusakum'), findsOneWidget);
    expect(find.text('نَفْس'), findsOneWidget);
    expect(find.text('الأصل'), findsOneWidget);
    expect(find.text('الجذر'), findsOneWidget);
    expect(find.text('الصيغة الصرفية'), findsOneWidget);
    expect(find.text('ن ف س'), findsOneWidget);
    expect(find.text('الإعراب والصرف'), findsOneWidget);
    expect(find.text('تقطيع الكلمة'), findsOneWidget);
    expect(find.byKey(const ValueKey('word-sheet-search-root')), findsOneWidget);
    expect(find.byKey(const ValueKey('word-sheet-search-word')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('word sheet does not invent lexical data when none is supplied', (tester) async {
    var copiedWord = false;
    var copiedAyah = false;
    var searchedWord = false;

    await tester.pumpWidget(MaterialApp(
      theme: MomkenQuranTheme.light(),
      home: Scaffold(
        body: ReaderWordDetailsSheet(
          wordText: 'الرَّحْمَٰنِ',
          surahName: 'الفاتحة',
          ayahNumber: 1,
          wordNumber: 3,
          onClose: () {},
          onCopyWord: () => copiedWord = true,
          onCopyAyah: () => copiedAyah = true,
          onSearchWord: () => searchedWord = true,
        ),
      ),
    ));

    expect(find.text('المعنى اللفظي'), findsNothing);
    expect(find.byKey(const ValueKey('word-sheet-search-root')), findsNothing);
    expect(find.byKey(const ValueKey('word-sheet-search-word')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('word-sheet-copy-word')));
    await tester.tap(find.byKey(const ValueKey('word-sheet-copy-ayah')));
    await tester.tap(find.byKey(const ValueKey('word-sheet-search-word')));
    expect(copiedWord, isTrue);
    expect(copiedAyah, isTrue);
    expect(searchedWord, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lexical detail chips open the shared record detail model', (tester) async {
    ReaderDatabaseRecord? selectedRecord;
    await tester.pumpWidget(MaterialApp(
      theme: MomkenQuranTheme.light(),
      home: Scaffold(
        body: ReaderWordDetailsSheet(
          wordText: 'بِسْمِ',
          surahName: 'الفاتحة',
          ayahNumber: 1,
          wordNumber: 1,
          lexicalDetails: const ReaderWordLexicalDetails(
            lemma: 'اسم',
            root: 'س م و',
            stem: 'سْمِ',
          ),
          onClose: () {},
          onCopyWord: () {},
          onCopyAyah: () {},
          onSearchWord: () {},
          onShowDatabaseRecord: (record) => selectedRecord = record,
        ),
      ),
    ));

    await tester.tap(find.text('الأصل'));
    expect(selectedRecord?.title, 'الأصل');
    expect(selectedRecord?.fields.single.value, 'اسم');
    expect(selectedRecord?.source, 'word-lemma.db');
    expect(tester.takeException(), isNull);
  });
}
