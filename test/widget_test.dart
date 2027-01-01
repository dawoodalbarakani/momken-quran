import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/main.dart';
import 'package:momken_quran/data/reader_preferences.dart';
import 'package:momken_quran/screens/reader_tools.dart';
import 'package:momken_quran/screens/reader_copy_actions.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

void main() {
  testWidgets('word details copy actions copy the exact selected text', (tester) async {
    var copiedWord = '';
    var copiedAyah = '';
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ReaderCopyActions(
          onCopyWord: () => copiedWord = 'الرَّحْمَٰنِ',
          onCopyAyah: () => copiedAyah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        ),
      ),
    ));

    await tester.tap(find.text('نسخ الكلمة'));
    await tester.tap(find.text('نسخ الآية'));

    expect(copiedWord, 'الرَّحْمَٰنِ');
    expect(copiedAyah, 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
  });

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
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('reader-top-controls')),
        matching: find.byType(AnimatedSlide),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('reader-bottom-controls')),
        matching: find.byType(AnimatedSlide),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('reader-page-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-page-footer')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('reader-top-controls')),
        matching: find.byKey(const ValueKey('reader-page-header')),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('reader-bottom-controls')),
        matching: find.byKey(const ValueKey('reader-page-footer')),
      ),
      findsNothing,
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

    await tester.tapAt(const Offset(180, 350));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-top-controls'))).opacity,
      0,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-bottom-controls'))).opacity,
      0,
    );
    expect(find.byKey(const ValueKey('reader-page-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-page-footer')), findsOneWidget);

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

  testWidgets('a long press does not toggle reader controls', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final gesture = await tester.startGesture(const Offset(180, 350));
    await tester.pump(const Duration(milliseconds: 600));

    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-top-controls'))).opacity,
      0,
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byKey(const ValueKey('reader-bottom-controls'))).opacity,
      0,
    );

    await gesture.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a swipe that returns to its origin does not toggle reader controls', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final gesture = await tester.startGesture(const Offset(180, 350));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.up();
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

  testWidgets('reader app uses the forest and parchment surfaces', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFFFAF6EE));
    expect(app.darkTheme?.scaffoldBackgroundColor, const Color(0xFF1F221E));
  });

  testWidgets('reader toolbar actions meet the 48dp target size', (tester) async {
    await tester.pumpWidget(const MomkenQuranApp());

    for (final tooltip in const [
      'الإعدادات',
      'الصفحة السابقة',
      'الصفحة التالية',
    ]) {
      final button = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) => widget is IconButton && widget.tooltip == tooltip,
        ),
      );
      expect(button.constraints?.minWidth, greaterThanOrEqualTo(48));
      expect(button.constraints?.minHeight, greaterThanOrEqualTo(48));
    }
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
    for (final pageKey in const [
      ValueKey('reader-page-header'),
      ValueKey('reader-page-footer'),
    ]) {
      expect(
        find.ancestor(
          of: find.byKey(pageKey),
          matching: find.byType(SafeArea),
        ),
        findsNothing,
      );
    }
  });

  testWidgets('reader navigation actions live in the side panel', (tester) async {
    var selectedAction = -1;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ReaderNavigationPanel(
          currentPage: 1,
          onSelectPage: _noopPage,
          onAction: (index) => selectedAction = index,
        ),
      ),
    ));

    expect(find.text('الملاحظات'), findsOneWidget);
    expect(find.text('مميزة بنجمة'), findsOneWidget);
    expect(find.text('الفواصل'), findsOneWidget);
    expect(find.text('الختمة'), findsOneWidget);
    expect(find.text('السور'), findsWidgets);

    await tester.tap(find.text('الملاحظات'));
    expect(selectedAction, 0);
    await tester.tap(find.text('الختمة'));
    expect(selectedAction, 3);
  });


  testWidgets('page navigation accepts Arabic-Indic page numbers', (tester) async {
    var selectedPage = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                child: SizedBox(
                  height: 560,
                  child: ReaderNavigationPanel(
                    currentPage: 25,
                    onSelectPage: (page) => selectedPage = page,
                    onAction: _noopPage,
                  ),
                ),
              ),
            ),
            child: const Text('open index'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open index'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الصفحات'));
    await tester.pumpAndSettle();
    expect(find.text('موضع القراءة الحالي'), findsOneWidget);

    await tester.tap(find.text('إدخال رقم الصفحة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '٦٠٤');
    await tester.tap(find.text('انتقال'));
    await tester.pumpAndSettle();

    expect(selectedPage, 604);
  });

  testWidgets('page header places juz on the right and surah on the left', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ReaderPageHeader(surahName: 'الفاتحة', juzNumber: 1),
      ),
    ));
    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.text('الجزء ١'), findsOneWidget);
    final headerDecorations = find.descendant(
      of: find.byType(ReaderPageHeader),
      matching: find.byType(DecoratedBox),
    );
    final headerDecoration = tester.widget<DecoratedBox>(headerDecorations.first);
    expect(headerDecoration.decoration, isA<BoxDecoration>());
    final border = (headerDecoration.decoration as BoxDecoration).border as Border;
    expect(border.bottom.width, 0);
    final juz = tester.getRect(find.byKey(const ValueKey('reader-header-juz')));
    final surah = tester.getRect(find.byKey(const ValueKey('reader-header-surah')));
    expect(juz.center.dx, greaterThan(surah.center.dx));
  });

  testWidgets('odd page footer aligns right and even page footer aligns left', (tester) async {
    for (final pageNumber in [1, 2]) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ReaderPageFooter(
            pageNumber: pageNumber,
            divisions: const [
              QvpDivision(division: 'juz', line: 1, number: 1, surah: 1, ayah: 1, ayahIndex: 0),
              QvpDivision(division: 'rubuAlHizb', line: 1, number: 1, surah: 1, ayah: 1, ayahIndex: 0),
            ],
          ),
        ),
      ));
      expect(find.text('الصفحة ${_arabicNumberForTest(pageNumber)}'), findsOneWidget);
      expect(find.text('الجزء ١'), findsOneWidget);
      expect(find.text('ربع الحزب ١'), findsOneWidget);
      final footerAlignment = tester.widget<Align>(
        find.byKey(const ValueKey('reader-footer-content')),
      ).alignment;
      expect(
        footerAlignment,
        pageNumber.isOdd ? Alignment.centerRight : Alignment.centerLeft,
      );
    }
  });

  test('QVP settings restore safe defaults and clamp persisted values', () {
    final defaults = QvpReaderSettings.fromMap(const {});
    expect(defaults.lineSpacing, 1);
    expect(defaults.fillHeight, isTrue);
    expect(defaults.zoomMode, 'stepped');
    expect(defaults.tajweedEnabled, isTrue);
    final restored = QvpReaderSettings.fromMap({
      'lineSpacing': 9, 'padSide': -4, 'maxZoom': 50,
      'hitMaxDistance': 20, 'zoomMode': 'unsupported', 'panZoomEnabled': false,
    });
    expect(restored.lineSpacing, 1.5);
    expect(restored.padSide, 0);
    expect(restored.maxZoom, 12);
    expect(restored.hitMaxDistance, 12);
    expect(restored.zoomMode, 'stepped');
    expect(restored.panZoomEnabled, isFalse);
  });

  testWidgets('QVP settings controls update the reader configuration', (tester) async {
    var settings = const QvpReaderSettings();
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: ThemeMode.system, onThemeModeChanged: _noopTheme,
        oledBlack: false, onOledBlackChanged: (_) {},
        warmth: 0, onWarmthChanged: (_) {}, dim: 0, onDimChanged: (_) {},
        qvpSettings: settings, onQvpSettingsChanged: (value) => settings = value,
      ),
    ));
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('ألوان أحكام التجويد'), 280, scrollable: scrollable);
    await tester.tap(find.byKey(const ValueKey('qvp-tajweed-enabled')));
    expect(settings.tajweedEnabled, isFalse);
    await tester.scrollUntilVisible(find.text('التكبير والتحريك'), 280, scrollable: scrollable);
    await tester.ensureVisible(find.byKey(const ValueKey('qvp-pan-zoom')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('qvp-pan-zoom')));
    expect(settings.panZoomEnabled, isFalse);
    await tester.scrollUntilVisible(find.text('نمط التكبير'), 280, scrollable: scrollable);
    await tester.ensureVisible(find.byKey(const ValueKey('qvp-zoom-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('qvp-zoom-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مكبر').last);
    expect(settings.zoomMode, 'magnify');
  });

  testWidgets('manual QVP page appearance synchronizes the app theme', (tester) async {
    var settings = const QvpReaderSettings();
    var themeMode = ThemeMode.system;
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: themeMode,
        onThemeModeChanged: (value) => themeMode = value,
        oledBlack: false, onOledBlackChanged: (_) {},
        warmth: 0, onWarmthChanged: (_) {}, dim: 0, onDimChanged: (_) {},
        qvpSettings: settings,
        onQvpSettingsChanged: (value) => settings = value,
      ),
    ));

    final appearanceFinder = find.byKey(const ValueKey('qvp-page-appearance'));
    await tester.scrollUntilVisible(
      appearanceFinder,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final appearanceField = tester.widget<DropdownButtonFormField<String>>(
      appearanceFinder,
    );
    appearanceField.onChanged!('dark');
    expect(settings.pageAppearance, 'dark');
    expect(themeMode, ThemeMode.dark);

    appearanceField.onChanged!('paper');
    expect(settings.pageAppearance, 'paper');
    expect(themeMode, ThemeMode.light);
  });

  testWidgets('changing the app theme resets QVP page appearance to automatic', (tester) async {
    var settings = const QvpReaderSettings(pageAppearance: 'dark');
    var themeMode = ThemeMode.dark;
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: themeMode,
        onThemeModeChanged: (value) => themeMode = value,
        oledBlack: false, onOledBlackChanged: (_) {},
        warmth: 0, onWarmthChanged: (_) {}, dim: 0, onDimChanged: (_) {},
        qvpSettings: settings,
        onQvpSettingsChanged: (value) => settings = value,
      ),
    ));

    await tester.tap(find.text('حسب إعدادات الجهاز').last);
    expect(themeMode, ThemeMode.system);
    expect(settings.pageAppearance, 'auto');
  });

  testWidgets('QVP settings exposes the Tajweed legend action', (tester) async {
    var opened = false;
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: ThemeMode.system,
        onThemeModeChanged: _noopTheme,
        oledBlack: false,
        onOledBlackChanged: (_) {},
        warmth: 0,
        onWarmthChanged: (_) {},
        dim: 0,
        onDimChanged: (_) {},
        onShowTajweedLegend: () => opened = true,
      ),
    ));

    final action = find.byKey(const ValueKey('qvp-tajweed-legend'));
    await tester.scrollUntilVisible(
      action,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(action);
    expect(opened, isTrue);
  });

  testWidgets('settings allows the reader theme to be changed', (tester) async {
    var selected = ThemeMode.system;
    await tester.pumpWidget(MaterialApp(
      home: ReaderSettingsScreen(
        themeMode: selected,
        onThemeModeChanged: (mode) => selected = mode,
        oledBlack: false,
        onOledBlackChanged: (_) {},
        warmth: 0,
        onWarmthChanged: (_) {},
        dim: 0,
        onDimChanged: (_) {},
      ),
    ));

    await tester.tap(find.text('الوضع الداكن'));
    expect(selected, ThemeMode.dark);
  });

  testWidgets('Mushaf appearance preview follows the active app brightness', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.dark,
      home: ReaderSettingsScreen(
        themeMode: ThemeMode.dark,
        onThemeModeChanged: _noopTheme,
        oledBlack: false,
        onOledBlackChanged: (_) {},
        warmth: 0,
        onWarmthChanged: (_) {},
        dim: 0,
        onDimChanged: (_) {},
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quran-theme-ornament')), findsOneWidget);
    expect(find.text('مظهر المحرك: تلقائي حسب سمة التطبيق'), findsOneWidget);
    final appearanceSyncLabel = find.text('تلقائيًا مع مظهر التطبيق: الوضع الداكن');
    await tester.scrollUntilVisible(
      appearanceSyncLabel,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(appearanceSyncLabel, findsOneWidget);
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

  testWidgets('note editor returns trimmed text and can be dismissed safely', (tester) async {
    String? saved;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              saved = await showDialog<String>(
                context: context,
                builder: (_) => const ReaderNoteDialog(
                  title: 'إضافة ملاحظة',
                  saveLabel: 'حفظ',
                ),
              );
            },
            child: const Text('فتح المحرر'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('فتح المحرر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  ملاحظة اختبار  ');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(saved, 'ملاحظة اختبار');

    await tester.tap(find.text('فتح المحرر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('memorisation controls expose page and selected-ayah masking plus reveal actions', (tester) async {
    var maskPage = 0;
    var maskAyah = 0;
    var revealNext = 0;
    var hideBack = 0;
    var clearMask = 0;
    var toggleReveal = 0;
    double? revealPosition;
    var maskMode = 'hide';

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ReaderMemorizationSheet(
          hasSelectedAyah: true,
          revealEnabled: true,
          revealPosition: 0,
          revealStepCount: 5,
          maskedWords: 12,
          hiddenWords: 8,
          maskMode: maskMode,
          onMaskModeChanged: (value) => maskMode = value,
          onMaskSelectedAyah: () => maskAyah++,
          onMaskPage: () => maskPage++,
          onRevealNext: () => revealNext++,
          onHideBack: () => hideBack++,
          onClearMask: () => clearMask++,
          onToggleReveal: () => toggleReveal++,
          onRevealPositionChanged: (value) => revealPosition = value,
        ),
      ),
    ));

    await tester.tap(find.text('إخفاء').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حجب').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إخفاء الآية المحددة'));
    await tester.tap(find.text('إخفاء الصفحة'));
    await tester.tap(find.text('كشف الكلمة التالية'));
    await tester.tap(find.text('إخفاء الكلمة السابقة'));
    await tester.tap(find.text('إلغاء الإخفاء'));
    await tester.tap(find.text('التدريب على الصفحة'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(48, 0));
    await tester.pumpAndSettle();

    expect(revealPosition, isNotNull);
    expect(maskAyah, 1);
    expect(maskPage, 1);
    expect(revealNext, 1);
    expect(hideBack, 1);
    expect(clearMask, 1);
    expect(toggleReveal, 1);
    expect(maskMode, 'block');
    expect(find.text('8 من 12 كلمة مخفية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}

String _arabicNumberForTest(int value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().split('').map((d) => digits[int.parse(d)]).join();
}

void _noop() {}

void _noopPage(int _) {}

void _noopTheme(ThemeMode mode) {}
