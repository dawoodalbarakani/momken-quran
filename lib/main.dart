import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:momken_quran/data/qvp_data_repository.dart';
import 'package:momken_quran/data/quran_text_provider.dart';
import 'package:momken_quran/data/quran_research_database.dart';
import 'package:momken_quran/data/reader_preferences.dart';
import 'package:momken_quran/data/reader_library_store.dart';
import 'package:momken_quran/data/reading_plan_store.dart';
import 'package:momken_quran/screens/reader_tools.dart';
import 'package:momken_quran/screens/reader_audio_sheet.dart';
import 'package:momken_quran/screens/reader_ayah_passage_preview.dart';
import 'package:momken_quran/screens/reader_word_details_sheet.dart';
import 'package:momken_quran/screens/reader_database_record_sheet.dart';
import 'package:momken_quran/screens/reader_khatma_screen.dart';
import 'package:momken_quran/theme/momken_quran_theme.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MomkenQuranApp());
}

class MomkenQuranApp extends StatefulWidget {
  const MomkenQuranApp({super.key});

  @override
  State<MomkenQuranApp> createState() => _MomkenQuranAppState();
}

class _MomkenQuranAppState extends State<MomkenQuranApp> {
  ThemeMode _themeMode = ThemeMode.system;
  bool _oledBlack = false;
  double _warmth = 0;
  double _dim = 0;
  QvpReaderSettings _qvpSettings = const QvpReaderSettings();

  @override
  void initState() {
    super.initState();
    ReaderPreferences.loadThemeMode().then((mode) {
      if (mounted) setState(() => _themeMode = mode);
    });
    ReaderPreferences.loadOledBlack().then((enabled) {
      if (mounted) setState(() => _oledBlack = enabled);
    });
    ReaderPreferences.loadWarmth().then((value) { if (mounted) setState(() => _warmth = value); });
    ReaderPreferences.loadDim().then((value) { if (mounted) setState(() => _dim = value); });
    ReaderPreferences.loadQvpSettings().then((value) { if (mounted) setState(() => _qvpSettings = value); });
  }

  void _setWarmth(double value) { setState(() => _warmth = value.clamp(0.0, 1.0)); unawaited(ReaderPreferences.saveWarmth(_warmth)); }
  void _setDim(double value) { setState(() => _dim = value.clamp(0.0, .35)); unawaited(ReaderPreferences.saveDim(_dim)); }

  void _setQvpSettings(QvpReaderSettings value) { setState(() => _qvpSettings = value); unawaited(ReaderPreferences.saveQvpSettings(value)); }

  void _setOledBlack(bool enabled) {
    setState(() => _oledBlack = enabled);
    unawaited(ReaderPreferences.saveOledBlack(enabled));
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    unawaited(ReaderPreferences.saveThemeMode(mode));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مصحف ممكن',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: MomkenQuranTheme.light(),
      darkTheme: MomkenQuranTheme.dark(oledBlack: _oledBlack),
      themeMode: _themeMode,
      home: MushafReaderScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
        oledBlack: _oledBlack,
        onOledBlackChanged: _setOledBlack,
        warmth: _warmth,
        onWarmthChanged: _setWarmth,
        dim: _dim,
        onDimChanged: _setDim,
        qvpSettings: _qvpSettings,
        onQvpSettingsChanged: _setQvpSettings,
      ),
    );
  }
}

QvpZoomMode _qvpZoomMode(String value) => switch (value) {
  'continuous' => QvpZoomMode.continuous,
  'magnify' => QvpZoomMode.magnify,
  _ => QvpZoomMode.stepped,
};

class MushafReaderScreen extends StatefulWidget {
  const MushafReaderScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.oledBlack,
    required this.onOledBlackChanged,
    required this.warmth,
    required this.onWarmthChanged,
    required this.dim,
    required this.onDimChanged,
    required this.qvpSettings,
    required this.onQvpSettingsChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool oledBlack;
  final ValueChanged<bool> onOledBlackChanged;
  final double warmth;
  final ValueChanged<double> onWarmthChanged;
  final double dim;
  final ValueChanged<double> onDimChanged;
  final QvpReaderSettings qvpSettings;
  final ValueChanged<QvpReaderSettings> onQvpSettingsChanged;

  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

PageRouteBuilder<T> _readerPageRoute<T>(WidgetBuilder builder) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 210),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

String _arabicNumber(int value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().split('').map((digit) {
    final index = int.tryParse(digit);
    return index == null ? digit : digits[index];
  }).join();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  late final _researchDatabase = QuranResearchDatabase();
  late final _repository = QvpDataRepository(
    onDownloadProgress: (received, total) {
      if (!mounted || total <= 0) return;
      setState(() => _downloadProgress = (received / total).clamp(0.0, 1.0));
    },
  );
  final _view = QvpViewController();
  final _qvpViewKey = GlobalKey<QvpPageViewState>();

  QvpEngine? _engine;
  QvpAtlas? _atlas;
  QvpPage? _page;
  QvpTajweed? _tajweed;
  QvpOrnaments? _ornaments;
  bool? _lastDressDark;
  Object? _error;

  bool _initializing = true;
  double? _downloadProgress;
  bool _loadingPage = false;
  int _pageNumber = 1;
  int _wordHighlight = 0;
  int _letterStyleHandle = 0;
  int _tajweedHandle = 0;
  late bool _tajweedEnabled;
  int? _selectedSurah;
  int? _selectedAyah;
  String _maskMode = 'hide';
  bool _revealEnabled = false;
  int _revealPosition = -1;
  int _revealStepCount = 0;
  bool _controlsVisible = false;
  Timer? _controlsTimer;
  Timer? _longPressTimer;
  Offset? _pointerDownPosition;
  bool _longPressHandled = false;
  bool _pointerMoved = false;
  String _surahName = 'الفاتحة';
  int _juzNumber = 1;
  List<QvpDivision> _divisions = const [];

  @override
  void didUpdateWidget(covariant MushafReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.qvpSettings.zoomMode != widget.qvpSettings.zoomMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyQvpZoomMode();
      });
    }
    if (oldWidget.qvpSettings.tajweedEnabled != widget.qvpSettings.tajweedEnabled) {
      _tajweedEnabled = widget.qvpSettings.tajweedEnabled;
      final page = _page;
      if (_tajweedEnabled) {
        final scheme = _tajweed;
        if (page != null && scheme != null && page.hasLetters()) _tajweedHandle = page.styleTajweed(scheme);
      } else if (page != null && _tajweedHandle != 0) {
        page.removeStyle(_tajweedHandle);
        _tajweedHandle = 0;
      }
    }
  }
  bool _isPageDark(BuildContext context) {
    final mode = widget.qvpSettings.pageAppearance;
    return mode == 'dark' ||
        (mode == 'auto' && Theme.of(context).brightness == Brightness.dark);
  }

  void _dressPage(QvpPage page, {required bool dark, QvpOrnaments? set}) {
    final ornaments = set ?? _ornaments;
    if (ornaments == null || page.isDisposed) return;
    try {
      final info = page.dress(
        ornaments,
        QvpDressSpec(style: QvpDataRepository.mushaf, dark: dark),
      );
      if (info == null) {
        debugPrint('QVP ornaments do not match page ${page.page}.');
      }
    } catch (error) {
      debugPrint('Could not dress QVP page ${page.page}: $error');
    }
  }

  Color _readerPageInk(BuildContext context) {
    final mode = widget.qvpSettings.pageAppearance;
    if (mode == 'dark') return MomkenQuranTheme.darkInk;
    if (mode == 'light') return MomkenQuranTheme.ink;
    if (mode == 'paper') return const Color(0xFF4A3828);
    return Theme.of(context).brightness == Brightness.dark
        ? MomkenQuranTheme.darkInk
        : MomkenQuranTheme.forestDeep;
  }

  void _applyQvpZoomMode() {
    final mode = switch (widget.qvpSettings.zoomMode) {
      'continuous' => QvpZoomMode.continuous,
      'magnify' => QvpZoomMode.magnify,
      _ => QvpZoomMode.stepped,
    };
    _qvpViewKey.currentState?.setZoomMode(mode);
  }

  void _scheduleControlsHide() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  void _revealControls() {
    if (!mounted) return;
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _scheduleControlsHide();
  }

  void _toggleControls() {
    if (!mounted) return;
    _controlsTimer?.cancel();
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleControlsHide();
  }

  void _onPagePointerDown(PointerDownEvent event) {
    _longPressTimer?.cancel();
    _pointerDownPosition = event.localPosition;
    _longPressHandled = false;
    _pointerMoved = false;
    _longPressTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted || _pointerDownPosition == null) return;
      _longPressHandled = true;
      _handlePageLongPress(_pointerDownPosition!);
    });
  }

  void _onPagePointerMove(PointerMoveEvent event) {
    final down = _pointerDownPosition;
    if (down == null || (event.localPosition - down).distance < 12) return;
    _pointerMoved = true;
    _longPressTimer?.cancel();
  }

  void _onPagePointerUp(PointerUpEvent event) {
    final down = _pointerDownPosition;
    _pointerDownPosition = null;
    _longPressTimer?.cancel();
    if (_longPressHandled) {
      _longPressHandled = false;
      return;
    }
    if (down != null && !_pointerMoved &&
        (event.localPosition - down).distance < 12) {
      _toggleControls();
    }
    _pointerMoved = false;
  }

  void _handlePageLongPress(Offset localPosition) {
    final page = _page;
    if (page == null) return;
    try {
      final viewPosition = _view.toView(localPosition);
      final hit = page.hitTestView(
        viewPosition.dx,
        viewPosition.dy,
        QvpHitOptions(maxDistance: widget.qvpSettings.hitMaxDistance),
      );
      if (hit == null) return;

      if (hit.word >= 0 && hit.word < page.words.length) {
        final word = page.words[hit.word];
        QvpLetter? selectedLetter;
        String? selectedMarkName;
        int? tajweedClassIndex;
        if (page.hasLetters()) {
          final letterHit = page.hitTestLetterView(viewPosition.dx, viewPosition.dy, QvpHitOptions(maxDistance: widget.qvpSettings.hitMaxDistance));
          if (letterHit != null && letterHit.isExact && letterHit.word == hit.word && letterHit.letter >= 0) {
            final candidate = page.letter(hit.word, letterHit.letter);
            if (candidate != null && candidate.hasInk) {
              selectedLetter = candidate;
              selectedMarkName = letterHit.markName.trim().isEmpty ? null : letterHit.markName.trim();
              final scheme = _tajweed;
              if (scheme != null && candidate.at >= 0) tajweedClassIndex = page.tajweedClassAt(scheme, hit.word, candidate.at);
              if (_letterStyleHandle != 0) { page.removeStyle(_letterStyleHandle); _letterStyleHandle = 0; }
              _letterStyleHandle = page.style(Sel.letter(hit.word, letterHit.letter), '#D6A447', transitionMs: 140, layer: QvpLayer.selection);
            }
          }
        }
        unawaited(_showWordDetails(word, selectedLetter: selectedLetter, selectedMarkName: selectedMarkName, tajweedClassIndex: tajweedClassIndex));
        return;
      }

      if (hit.decoration >= 0 &&
          hit.decoration < page.decorations.length) {
        final decoration = page.decorations[hit.decoration];
        if (decoration.surah > 0 && decoration.ayah > 0) {
          unawaited(_showAyahDetails(decoration.surah, decoration.ayah));
        }
      }
    } on StateError catch (error) {
      debugPrint('Long-press hit testing unavailable: $error');
    }
  }

  ({String surahName, int juzNumber, List<QvpDivision> divisions})
      _metadataFor(QvpPage page, QvpAtlas atlas) {
    if (page.words.isEmpty) {
      return (
        surahName: _surahName,
        juzNumber: _juzNumber,
        divisions: page.divisions(),
      );
    }
    final firstWord = page.words.first;
    return (
      surahName: atlas.surah(firstWord.surah)?.arabic ?? _surahName,
      juzNumber: atlas.juzOf(firstWord.surah, firstWord.ayah) ?? 1,
      divisions: page.divisions(),
    );
  }


  Future<void> _showTajweedLegend() async {
    final scheme = _tajweed;
    if (scheme == null) {
      _showMessage('تعذر تحميل دليل ألوان التجويد حاليًا');
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * .78,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              shrinkWrap: true,
              children: [
                Text(
                  'دليل ألوان التجويد',
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  scheme.name['ar'] ?? scheme.scheme,
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final entry in scheme.legend)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: QvpColor.toColor(entry.color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(sheetContext).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    title: Text(entry.label['ar'] ?? 'حكم تجويدي'),
                    subtitle: Text(
                      entry.classes
                          .where((index) => index >= 0 && index < scheme.classes.length)
                          .map((index) =>
                              scheme.classes[index].label['ar'] ??
                              scheme.classes[index].id)
                          .join('، '),
                    ),
                  ),
                const Divider(),
                Text(
                  'تلوين الحروف داخل صفحة المصحف يتطلب طبقة QVL المطابقة للصفحة. '
                  'يعرض هذا الدليل ألوان النسخة المعتمدة حتى عند عدم توفر تلك الطبقة.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                        color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _qvpOrnamentAttribution() {
    final ornaments = _ornaments;
    if (ornaments == null) return null;
    for (final ornament in ornaments.list) {
      if (ornament.style == QvpDataRepository.mushaf &&
          ornament.licence.attribution.trim().isNotEmpty) {
        return ornament.licence.attribution.trim();
      }
    }
    return null;
  }

  Future<void> _openSettings() async {
    _revealControls();
    await Navigator.of(context).push<void>(
      _readerPageRoute<void>(
        (_) => ReaderSettingsScreen(
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
          oledBlack: widget.oledBlack,
          onOledBlackChanged: widget.onOledBlackChanged,
          warmth: widget.warmth,
          onWarmthChanged: widget.onWarmthChanged,
          dim: widget.dim,
          onDimChanged: widget.onDimChanged,
          qvpSettings: widget.qvpSettings,
          onQvpSettingsChanged: widget.onQvpSettingsChanged,
          onShowTajweedLegend: _showTajweedLegend,
          ornamentAttribution: _qvpOrnamentAttribution(),
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    _revealControls();
    final target = await Navigator.of(context).push<ReaderSearchSelection>(
      _readerPageRoute<ReaderSearchSelection>((_) => ReaderSearchScreen(
        currentPage: _page,
        currentPageNumber: _pageNumber,
      )),
    );
    if (target == null) return;
    if (target.page != _pageNumber) await _loadPage(target.page);
    final wordIndex = target.wordIndex;
    final page = _page;
    if (wordIndex != null && page != null &&
        wordIndex >= 0 && wordIndex < page.words.length) {
      await _showWordDetails(page.words[wordIndex]);
    }
  }

  Future<void> _openNavigation() async {
    _revealControls();
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق الفهرس',
      barrierColor: Colors.black54,
      pageBuilder: (context, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
          child: ReaderNavigationPanel(
            currentPage: _pageNumber,
            onSelectPage: (page) => unawaited(_loadPage(page)),
            onAction: _onBottomNavigation,
          ),
        ),
      ),
    );
  }

  Future<void> _openAudio() async {
    _revealControls();
    final page = _page;
    if (page == null || page.words.isEmpty) {
      _showMessage('تعذر تحديد السورة الحالية للتلاوة');
      return;
    }
    final surah = page.words.first.surah;
    final surahName = _atlas?.surah(surah)?.arabic ?? 'السورة $surah';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ReaderAudioSheet(
        surah: surah,
        surahName: surahName,
      ),
    );
  }

  Future<void> _openMemorization() async {
    _revealControls();
    final page = _page;
    if (page == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) {
          void refresh() {
            if (mounted) setState(() {});
            setSheetState(() {});
          }

          return ReaderMemorizationSheet(
            hasSelectedAyah: _selectedSurah != null && _selectedAyah != null,
            revealEnabled: _revealEnabled,
            revealPosition: _revealPosition,
            revealStepCount: _revealStepCount,
            maskedWords: page.maskWords().length,
            hiddenWords: page.maskHidden().length,
            maskMode: _maskMode,
            onMaskModeChanged: (value) {
              _maskMode = value;
              refresh();
            },
            onMaskSelectedAyah: () {
              final surah = _selectedSurah;
              final ayah = _selectedAyah;
              if (surah == null || ayah == null) return;
              page.maskOptions(
                blockColor: QvpColor.fromColor(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              );
              page.mask(T.ayah(surah, ayah), _maskMode);
              refresh();
            },
            onMaskPage: () {
              page.maskOptions(
                blockColor: QvpColor.fromColor(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              );
              page.mask(T.page(), _maskMode);
              refresh();
            },
            onRevealNext: () {
              page.unmaskNext(1);
              refresh();
            },
            onHideBack: () {
              page.maskBack(1);
              refresh();
            },
            onClearMask: () {
              page.removeMask();
              page.revealStop();
              _revealEnabled = false;
              _revealPosition = -1;
              _revealStepCount = 0;
              refresh();
            },
            onToggleReveal: () {
              if (_revealEnabled) {
                page.revealStop();
                _revealEnabled = false;
                _revealPosition = -1;
                _revealStepCount = 0;
              } else {
                _revealStepCount = page.revealStart(
                  lit: 2,
                  grey: QvpColor.fromColor(
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  ink: QvpColor.fromColor(
                    Theme.of(context).colorScheme.onSurface,
                  ),
                  transitionMs: 150,
                );
                _revealPosition = -1;
                _revealEnabled = true;
              }
              refresh();
            },
            onRevealPositionChanged: (value) {
              _revealPosition = value.round();
              page.revealGoto(_revealPosition);
              refresh();
            },
          );
        },
      ),
    );
  }

  Future<void> _openToday() async {
    _revealControls();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ReaderTodaySheet(
        currentPage: _pageNumber,
        onContinue: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _openKhatma() async {
    _revealControls();
    await Navigator.of(context).push<void>(
      _readerPageRoute<void>(
        (_) => ReaderKhatmaScreen(
          currentPage: _pageNumber,
          onContinue: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _onBottomNavigation(int index) {
    _revealControls();
    switch (index) {
      case 0:
        unawaited(_openLibrary(ReaderLibraryKind.note));
        break;
      case 1:
        unawaited(_openLibrary(ReaderLibraryKind.favorite));
        break;
      case 2:
        unawaited(_openLibrary(ReaderLibraryKind.bookmark));
        break;
      case 3:
        unawaited(_openKhatma());
        break;
    }
  }

  Future<void> _openLibrary(ReaderLibraryKind kind) async {
    await Navigator.of(context).push<void>(
      _readerPageRoute<void>(
        (_) => ReaderLibraryScreen(
          kind: kind,
          onSelectPage: (page) => unawaited(_loadPage(page)),
        ),
      ),
    );
  }

  Future<void> _saveLibraryEntry({
    required ReaderLibraryKind kind,
    required int surah,
    required int ayah,
    required String text,
  }) async {
    var note = '';
    if (kind == ReaderLibraryKind.note) {
      final result = await showDialog<String>(
        context: context,
        builder: (_) => const ReaderNoteDialog(
          title: 'إضافة ملاحظة للآية',
          saveLabel: 'حفظ',
        ),
      );
      if (result == null || result.isEmpty || !mounted) return;
      note = result;
    }

    await ReaderLibraryStore.save(ReaderLibraryEntry(
      id: ReaderLibraryStore.entryId(kind, surah, ayah),
      kind: kind,
      surah: surah,
      ayah: ayah,
      page: _pageNumber,
      text: text,
      note: note,
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    _showMessage(switch (kind) {
      ReaderLibraryKind.favorite => 'أُضيفت الآية إلى المفضلة',
      ReaderLibraryKind.bookmark => 'تم حفظ الفاصل المرجعي',
      ReaderLibraryKind.note => 'تم حفظ الملاحظة على هذا الجهاز',
    });
  }

  @override
  void initState() {
    super.initState();
    _tajweedEnabled = widget.qvpSettings.tajweedEnabled;
    if (kIsWeb) {
      unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      unawaited(SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
      ));
    } else {
      unawaited(SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: const [],
      ));
    }
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    QvpEngine? engine;
    QvpAtlas? atlas;
    QvpPage? page;
    QvpTajweed? tajweed;
    QvpOrnaments? ornaments;
    try {
      engine = kIsWeb ? await QvpEngine.initWeb() : QvpEngine.open();
      atlas = await _repository.loadAtlas(engine);
      try {
        ornaments = await _repository.loadOrnaments(engine);
      } catch (error) {
        debugPrint('QVP ornaments unavailable; retaining printed page ornaments: $error');
      }
      try {
        tajweed = await _repository.loadTajweed(engine);
      } catch (error) {
        debugPrint('Tajweed scheme unavailable: $error');
      }
      final savedPage = await ReaderLibraryStore.lastPage();
      page = await _repository.loadPage(engine, savedPage);
      try {
        await _repository.attachLetters(page, savedPage);
      } catch (error) {
        debugPrint('Letter layer unavailable for page 1: $error');
      }
      if (_tajweedEnabled && page.hasLetters() && tajweed != null) {
        _tajweedHandle = page.styleTajweed(tajweed);
      }
      final pageDark = _isPageDark(context);
      if (ornaments != null) _dressPage(page, dark: pageDark, set: ornaments);
      _lastDressDark = pageDark;
      final metadata = _metadataFor(page, atlas);
      if (!mounted) {
        page.dispose();
        tajweed?.dispose();
        ornaments?.dispose();
        atlas.dispose();
        engine.dispose();
        return;
      }
      setState(() {
        _engine = engine;
        _atlas = atlas;
        _tajweed = tajweed;
        _ornaments = ornaments;
        _surahName = metadata.surahName;
        _juzNumber = metadata.juzNumber;
        _divisions = metadata.divisions;
        _page = page;
        _pageNumber = savedPage;
        _initializing = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyQvpZoomMode();
      });
      unawaited(ReadingPlanStore.recordPageRead(savedPage));
    } catch (error) {
      page?.dispose();
      tajweed?.dispose();
      ornaments?.dispose();
      atlas?.dispose();
      engine?.dispose();
      if (!mounted) return;
      setState(() {
        _error = error;
        _initializing = false;
      });
    }
  }

  Future<void> _loadPage(int target) async {
    final engine = _engine;
    if (engine == null || _loadingPage || target < 1 || target > 604) {
      return;
    }

    setState(() {
      _loadingPage = true;
      _wordHighlight = 0;
    });

    QvpPage? pendingPage;
    try {
      final next = await _repository.loadPage(engine, target);
      pendingPage = next;
      try {
        await _repository.attachLetters(next, target);
      } catch (error) {
        debugPrint('Letter layer unavailable for page $target: $error');
      }
      final metadata = _metadataFor(next, _atlas!);
      final scheme = _tajweed;
      if (_tajweedEnabled && scheme != null && next.hasLetters()) {
        _tajweedHandle = next.styleTajweed(scheme);
      }
      _dressPage(next, dark: _isPageDark(context));
      if (!mounted) {
        next.dispose();
        return;
      }

      final previous = _page;
      setState(() {
        _page = next;
        _pageNumber = target;
        _selectedSurah = null;
        _selectedAyah = null;
        _revealEnabled = false;
        _revealPosition = -1;
        _revealStepCount = 0;
        _surahName = metadata.surahName;
        _juzNumber = metadata.juzNumber;
        _divisions = metadata.divisions;
        _loadingPage = false;
      });
      unawaited(ReaderLibraryStore.saveLastPage(target));
      unawaited(ReadingPlanStore.recordPageRead(target));

      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          previous.dispose();
        });
      }
      pendingPage = null;
      _view.fit();
    } catch (error) {
      pendingPage?.dispose();
      if (!mounted) return;
      setState(() {
        _loadingPage = false;
        _error = error;
      });
    }
  }

  void _retry() {
    if (_engine == null) {
      setState(() {
        _initializing = true;
        _error = null;
      });
      unawaited(_initialize());
    } else {
      setState(() => _error = null);
      unawaited(_loadPage(_pageNumber));
    }
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    ));
    _page?.dispose();
    _tajweed?.dispose();
    _ornaments?.dispose();
    _atlas?.dispose();
    _engine?.dispose();
    _controlsTimer?.cancel();
    _longPressTimer?.cancel();
    _view.dispose();
    _repository.dispose();
    unawaited(_researchDatabase.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final view = _qvpViewKey.currentState;
      final mode = _qvpZoomMode(widget.qvpSettings.zoomMode);
      if (mounted && view != null && view.zoom.mode != mode) view.setZoomMode(mode);
    });
    final page = _page;
    final pageAppearance = widget.qvpSettings.pageAppearance;
    final isDark = _isPageDark(context);
    if (_lastDressDark != isDark) {
      _lastDressDark = isDark;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page != null) _dressPage(_page!, dark: isDark);
      });
    }
    final paper = switch (pageAppearance) {
      'dark' => MomkenQuranTheme.darkGreen,
      'light' => MomkenQuranTheme.parchment,
      'paper' => const Color(0xFFF8F1E3),
      _ => isDark ? MomkenQuranTheme.darkGreen : MomkenQuranTheme.parchment,
    };
    final ink = switch (pageAppearance) {
      'dark' => MomkenQuranTheme.darkInk,
      'light' => MomkenQuranTheme.ink,
      'paper' => const Color(0xFF4A3828),
      _ => isDark
          ? MomkenQuranTheme.darkInk
          : MomkenQuranTheme.forestDeep,
    };
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: paper,
        body: Stack(
            fit: StackFit.expand,
            children: [
              Listener(
                onPointerDown: _onPagePointerDown,
                onPointerMove: _onPagePointerMove,
                onPointerUp: _onPagePointerUp,
                onPointerCancel: (_) {
                  _pointerDownPosition = null;
                  _pointerMoved = false;
                  _longPressTimer?.cancel();
                  _longPressHandled = false;
                },
                child: _initializing
                    ? _LoadingState(progress: _downloadProgress)
                    : _error != null
                        ? _ErrorState(error: _error!, onRetry: _retry)
                        : page == null
                            ? _LoadingState(progress: _downloadProgress)
                            : QvpPageView(
                                key: _qvpViewKey,
                                page: page,
                                labelLanguage: QvpLanguage.arabic,
                                onSwipe: (pages) =>
                                    unawaited(_loadPage(_pageNumber + pages)),
                                selectionEnabled: false,
                                panZoomEnabled: widget.qvpSettings.panZoomEnabled,
                                maxZoom: widget.qvpSettings.maxZoom,
                                hitMaxDistance: widget.qvpSettings.hitMaxDistance,
                                paperShadow: false,
                                controller: _view,
                                layout: QvpViewLayout(
                                  // The header and footer are permanent parts of the page.
                                  // Toolbars are independent overlays and reserve space only
                                  // while visible.
                                  padTop: 42,
                                  padBottom: 42,
                                  padSide: widget.qvpSettings.padSide,
                                  lineSpacing: widget.qvpSettings.lineSpacing,
                                  maxAspectSlack: widget.qvpSettings.maxAspectSlack,
                                  surahHeaderFrames: widget.qvpSettings.surahHeaderFrames,
                                  gridLines: page.nLines,
                                  // Preserve the printed pitch on pages 1-2. From page 3,
                                  // QVP distributes the available vertical space between lines.
                                  fillHeight: _pageNumber >= 3 && widget.qvpSettings.fillHeight,
                                ),
                                paper: paper,
                                defaultInk: ink,
                              ),
              ),
              if (widget.warmth > 0 || widget.dim > 0)
                Positioned.fill(child: IgnorePointer(child: Column(children: [
                  if (widget.warmth > 0) Expanded(child: ColoredBox(color: Color.lerp(Colors.transparent, const Color(0xFFFFB45C), widget.warmth * .22)!)),
                  if (widget.dim > 0) Expanded(child: ColoredBox(color: Colors.black.withValues(alpha: widget.dim))),
                ]))),
              if (_loadingPage)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              // These two components belong to the mushaf page itself, not reader controls.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: KeyedSubtree(
                  key: const ValueKey('reader-page-header'),
                  child: ReaderPageHeader(
                    surahName: _surahName,
                    juzNumber: _juzNumber,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: KeyedSubtree(
                  key: const ValueKey('reader-page-footer'),
                  child: ReaderPageFooter(
                    pageNumber: _pageNumber,
                    divisions: _divisions,
                  ),
                ),
              ),
              // Toolbars remain independent, transient reader controls.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: AnimatedSlide(
                    offset: _controlsVisible ? Offset.zero : const Offset(0, -.045),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      key: const ValueKey('reader-top-controls'),
                      opacity: _controlsVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Material(
                        color: paper.withValues(alpha: isDark ? .97 : .96),
                        elevation: 3,
                        child: _ReaderToolbar(
                          ink: ink,
                          onSettings: _openSettings,
                          onCalendar: _openToday,
                          onSearch: _openSearch,
                          onMenu: _openNavigation,
                          onTajweed: _toggleTajweed,
                          tajweedEnabled: _tajweedEnabled,
                          onMemorization: _openMemorization,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: AnimatedSlide(
                    offset: _controlsVisible ? Offset.zero : const Offset(0, .045),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      key: const ValueKey('reader-bottom-controls'),
                      opacity: _controlsVisible ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Material(
                        color: paper.withValues(alpha: isDark ? .98 : .97),
                        elevation: 4,
                        child: _ReaderControls(
                          ink: ink,
                          paper: paper,
                          pageNumber: _pageNumber,
                          onPageChanged: (value) {
                            _revealControls();
                            unawaited(_loadPage(value.round()));
                          },
                          onPrevious: () {
                            _revealControls();
                            unawaited(_loadPage(_pageNumber - 1));
                          },
                          onNext: () {
                            _revealControls();
                            unawaited(_loadPage(_pageNumber + 1));
                          },
                          onPlay: () => unawaited(_openAudio()),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ),
    );
  }

  void _toggleTajweed() {
    _revealControls();
    final page = _page;
    final scheme = _tajweed;
    if (page == null || scheme == null || !page.hasLetters()) {
      _showMessage('بيانات التجويد غير متاحة لهذه الصفحة');
      return;
    }
    widget.onQvpSettingsChanged(widget.qvpSettings.copyWith(tajweedEnabled: !_tajweedEnabled));
  }

  Future<void> _showAyahDetails(int surah, int ayah) async {
    final page = _page;
    if (page == null) return;
    _selectedSurah = surah;
    _selectedAyah = ayah;
    if (_wordHighlight != 0) page.removeHighlight(_wordHighlight);
    _wordHighlight = page.highlight(
      T.ayah(surah, ayah),
      const QvpHighlightStyle(
        mode: 'band',
        band: '#8A9A8640',
        transitionMs: 160,
        layer: QvpLayer.selection,
      ),
    );
    final ayahText = await quranAyahText(surah, ayah) ?? page.text('$surah:$ayah');
    ResearchAyahMorphology? ayahMorphology;
    List<SimilarAyahMatch> similarAyahs = const [];
    List<AyahThemeRecord> ayahThemes = const [];
    List<QuranTopicRecord> ayahTopics = const [];
    try {
      ayahMorphology = await _researchDatabase.lookupAyahMorphology(surah, ayah);
    } catch (error) {
      debugPrint('Ayah morphology lookup unavailable: $error');
    }
    try {
      similarAyahs = await _researchDatabase.findSimilarAyahs(surah, ayah);
    } catch (error) {
      debugPrint('Similar ayah lookup unavailable: $error');
    }
    try {
      ayahThemes = await _researchDatabase.findThemesForAyah(surah, ayah);
    } catch (error) {
      debugPrint('Ayah theme lookup unavailable: $error');
    }
    try {
      ayahTopics = await _researchDatabase.findTopicsForAyah(surah, ayah);
    } catch (error) {
      debugPrint('Ayah topic lookup unavailable: $error');
    }
    if (!mounted || !identical(_page, page) || !context.mounted) return;
    final surahName = _atlas?.surah(surah)?.arabic ?? 'السورة $surah';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'تفاصيل الآية',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$surahName • الآية ${_arabicNumber(ayah)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'معاينة الآية بمحرك QVP',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        if (_engine != null && _atlas != null)
                          ReaderAyahPassagePreview(
                            engine: _engine!,
                            atlas: _atlas!,
                            repository: _repository,
                            currentPage: page,
                            surah: surah,
                            ayah: ayah,
                            ink: _readerPageInk(context),
                            ornaments: _ornaments,
                            dark: _isPageDark(context),
                            tajweed: _tajweed,
                            tajweedEnabled: _tajweedEnabled,
                          ),
                      ],
                    ),
                  ),
                ),
                if (_buildResearchPreview(
                  ayahMorphology: ayahMorphology,
                  similarAyahs: similarAyahs,
                  themes: ayahThemes,
                  topics: ayahTopics,
                ) case final researchPreview?) ...[
                  const SizedBox(height: 14),
                  researchPreview,
                ],
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _saveLibraryEntry(
                        kind: ReaderLibraryKind.favorite,
                        surah: surah,
                        ayah: ayah,
                        text: ayahText,
                      ),
                      icon: const Icon(Icons.star_outline_rounded),
                      label: const Text('إضافة للمفضلة'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _saveLibraryEntry(
                        kind: ReaderLibraryKind.bookmark,
                        surah: surah,
                        ayah: ayah,
                        text: ayahText,
                      ),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('حفظ فاصل'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _saveLibraryEntry(
                        kind: ReaderLibraryKind.note,
                        surah: surah,
                        ayah: ayah,
                        text: ayahText,
                      ),
                      icon: const Icon(Icons.note_add_outlined),
                      label: const Text('إضافة ملاحظة'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _showMessage(
                    'سيُربط التفسير بمصدر مستقل موثوق في مرحلة التفسير',
                  ),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('التفسير غير متاح بعد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showWordDetails(
    QvpWordInfo word, {
    QvpLetter? selectedLetter,
    String? selectedMarkName,
    int? tajweedClassIndex,
  }) async {
    final page = _page;
    if (page == null) return;
    _selectedSurah = word.surah;
    _selectedAyah = word.ayah;
    if (_wordHighlight != 0) page.removeHighlight(_wordHighlight);
    _wordHighlight = page.highlight(
      T.word(word.index),
      const QvpHighlightStyle(
        mode: 'band',
        band: '#8A9A8640',
        transitionMs: 160,
        layer: QvpLayer.selection,
      ),
    );

    final wordText = page.wordTextStandard(word.index);
    final wordSvg = page.cropSvg(T.word(word.index));
    final ayahText = page.text('${word.surah}:${word.ayah}');
    ResearchWordDetails? wordResearch;
    ResearchAyahMorphology? ayahMorphology;
    List<SimilarAyahMatch> similarAyahs = const [];
    List<AyahThemeRecord> ayahThemes = const [];
    List<QuranTopicRecord> ayahTopics = const [];
    try {
      wordResearch = await _researchDatabase.lookupWord(word.surah, word.ayah, word.word);
    } catch (error) {
      debugPrint('Word morphology lookup unavailable: $error');
    }
    try {
      ayahMorphology = await _researchDatabase.lookupAyahMorphology(word.surah, word.ayah);
    } catch (error) {
      debugPrint('Ayah morphology lookup unavailable: $error');
    }
    try {
      similarAyahs = await _researchDatabase.findSimilarAyahs(word.surah, word.ayah);
    } catch (error) {
      debugPrint('Similar ayah lookup unavailable: $error');
    }
    try {
      ayahThemes = await _researchDatabase.findThemesForAyah(word.surah, word.ayah);
    } catch (error) {
      debugPrint('Ayah theme lookup unavailable: $error');
    }
    try {
      ayahTopics = await _researchDatabase.findTopicsForAyah(word.surah, word.ayah);
    } catch (error) {
      debugPrint('Ayah topic lookup unavailable: $error');
    }
    if (!mounted || !identical(_page, page)) return;
    final tajweedLabel = _tajweed != null &&
            tajweedClassIndex != null &&
            tajweedClassIndex >= 0 &&
            tajweedClassIndex < _tajweed!.classes.length
        ? (_tajweed!.classes[tajweedClassIndex].label['ar'] ??
            _tajweed!.classes[tajweedClassIndex].id)
        : null;
    if (!context.mounted) return;
    final surahName =
        _atlas?.surah(word.surah)?.arabic ?? 'السورة ${word.surah}';

    final letterDetails = selectedLetter == null
        ? null
        : [
            'الحرف المحدد: ${selectedLetter.text}',
            if (selectedMarkName != null) 'العلامة: $selectedMarkName',
            if (tajweedLabel != null) 'حكم التجويد: $tajweedLabel',
          ].join('  •  ');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black38,
      builder: (sheetContext) => ReaderWordDetailsSheet(
        wordText: wordText,
        surahName: surahName,
        ayahNumber: word.ayah,
        wordNumber: word.word,
        wordCrop: wordSvg != null && wordSvg.isNotEmpty
            ? SvgPicture.string(
                wordSvg,
                key: const ValueKey('qvp-word-crop'),
                fit: BoxFit.contain,
                semanticsLabel: 'قصاصة الكلمة المحددة من صفحة المصحف',
              )
            : null,
        selectedLetterDetails: letterDetails,
        lexicalDetails: wordResearch == null
            ? null
            : ReaderWordLexicalDetails(
                lemma: wordResearch.lemma,
                root: wordResearch.root,
                stem: wordResearch.stem,
              ),
        researchPreview: _buildResearchPreview(
          ayahMorphology: ayahMorphology,
          similarAyahs: similarAyahs,
          themes: ayahThemes,
          topics: ayahTopics,
        ),
        onClose: () => Navigator.of(sheetContext).pop(),
        onCopyWord: () => unawaited(_copyReaderText(
          wordText,
          successMessage: 'تم نسخ الكلمة',
        )),
        onCopyAyah: () => unawaited(_copyReaderText(
          ayahText,
          successMessage: 'تم نسخ الآية',
        )),
        onSearchWord: () {
          Navigator.of(sheetContext).pop();
          unawaited(_openSearch());
        },
        onShowDatabaseRecord: (record) => unawaited(_showResearchRecord(record)),
        ayahPreview: _engine != null && _atlas != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'معاينة الآية بمحرك QVP',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ReaderAyahPassagePreview(
                    engine: _engine!,
                    atlas: _atlas!,
                    repository: _repository,
                    currentPage: page,
                    surah: word.surah,
                    ayah: word.ayah,
                    ink: _readerPageInk(context),
                    ornaments: _ornaments,
                    dark: _isPageDark(context),
                    tajweed: _tajweed,
                    tajweedEnabled: _tajweedEnabled,
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Future<void> _showResearchRecord(ReaderDatabaseRecord record) =>
      ReaderDatabaseRecordSheet.show(context, record: record);

  Widget? _buildResearchPreview({
    required ResearchAyahMorphology? ayahMorphology,
    required List<SimilarAyahMatch> similarAyahs,
    required List<AyahThemeRecord> themes,
    required List<QuranTopicRecord> topics,
  }) {
    final hasMorphology = ayahMorphology != null &&
        [ayahMorphology.lemmas, ayahMorphology.roots, ayahMorphology.stems]
            .any((value) => value != null && value.trim().isNotEmpty);
    if (!hasMorphology && similarAyahs.isEmpty && themes.isEmpty && topics.isEmpty) {
      return null;
    }

    final tiles = <Widget>[];
    if (ayahMorphology?.lemmas?.trim().isNotEmpty ?? false) {
      tiles.add(_researchRecordTile(
        title: 'الأصل',
        subtitle: ayahMorphology!.lemmas!,
        record: ReaderDatabaseRecord(
          category: 'تحليل الآية',
          title: 'الأصل',
          subtitle: 'بيانات الآية ${_arabicNumber(_selectedAyah ?? 0)}',
          fields: [ReaderDatabaseRecordField(label: 'الأصل', value: ayahMorphology.lemmas!)],
          source: 'ayah-lemma.db',
        ),
      ));
    }
    if (ayahMorphology?.roots?.trim().isNotEmpty ?? false) {
      tiles.add(_researchRecordTile(
        title: 'الجذر',
        subtitle: ayahMorphology!.roots!,
        record: ReaderDatabaseRecord(
          category: 'تحليل الآية',
          title: 'الجذر',
          fields: [ReaderDatabaseRecordField(label: 'الجذور', value: ayahMorphology.roots!)],
          source: 'ayah-root.db',
        ),
      ));
    }
    if (ayahMorphology?.stems?.trim().isNotEmpty ?? false) {
      tiles.add(_researchRecordTile(
        title: 'الصيغة الصرفية',
        subtitle: ayahMorphology!.stems!,
        record: ReaderDatabaseRecord(
          category: 'تحليل الآية',
          title: 'الصيغة الصرفية',
          fields: [ReaderDatabaseRecordField(label: 'الصيغ الصرفية', value: ayahMorphology.stems!)],
          source: 'ayah-stem.db',
        ),
      ));
    }

    for (final theme in themes) {
      tiles.add(_researchRecordTile(
        title: theme.theme,
        subtitle: 'السورة ${_arabicNumber(theme.surahNumber)} • الآيات ${_arabicNumber(theme.ayahFrom)}–${_arabicNumber(theme.ayahTo)}',
        record: ReaderDatabaseRecord(
          category: 'موضوع قرآني',
          title: theme.theme,
          subtitle: 'سجل من قاعدة موضوعات الآيات',
          fields: [
            ReaderDatabaseRecordField(label: 'رقم السورة', value: theme.surahNumber.toString()),
            ReaderDatabaseRecordField(label: 'من الآية', value: theme.ayahFrom.toString()),
            ReaderDatabaseRecordField(label: 'إلى الآية', value: theme.ayahTo.toString()),
            ReaderDatabaseRecordField(label: 'عدد الآيات', value: theme.totalAyahs.toString()),
            if (theme.keywords.trim().isNotEmpty)
              ReaderDatabaseRecordField(label: 'الكلمات المفتاحية', value: theme.keywords),
          ],
          source: 'ayah-themes.db',
        ),
      ));
    }

    for (final topic in topics) {
      tiles.add(_researchRecordTile(
        title: topic.arabicName?.isNotEmpty == true ? topic.arabicName! : topic.name,
        subtitle: topic.description?.isNotEmpty == true ? topic.description! : 'معرّف التصنيف: ${topic.id}',
        record: ReaderDatabaseRecord(
          category: 'تصنيف معرفي',
          title: topic.arabicName?.isNotEmpty == true ? topic.arabicName! : topic.name,
          description: topic.description,
          fields: [
            ReaderDatabaseRecordField(label: 'المعرّف', value: topic.id.toString()),
            ReaderDatabaseRecordField(label: 'الاسم', value: topic.name),
            if (topic.arabicName?.isNotEmpty == true)
              ReaderDatabaseRecordField(label: 'الاسم العربي', value: topic.arabicName!),
            if (topic.parentId != null)
              ReaderDatabaseRecordField(label: 'التصنيف الأب', value: topic.parentId.toString()),
            if (topic.thematicParentId != null)
              ReaderDatabaseRecordField(label: 'الأب الموضوعي', value: topic.thematicParentId.toString()),
            if (topic.ontologyParentId != null)
              ReaderDatabaseRecordField(label: 'الأب الأنطولوجي', value: topic.ontologyParentId.toString()),
            if (topic.thematic != null)
              ReaderDatabaseRecordField(label: 'التصنيف الموضوعي', value: topic.thematic.toString()),
            if (topic.ontology != null)
              ReaderDatabaseRecordField(label: 'التصنيف الأنطولوجي', value: topic.ontology.toString()),
            if (topic.relatedTopics?.isNotEmpty == true)
              ReaderDatabaseRecordField(label: 'موضوعات مرتبطة', value: topic.relatedTopics!),
            if (topic.wikiLink?.isNotEmpty == true)
              ReaderDatabaseRecordField(label: 'رابط مرجعي', value: topic.wikiLink!),
          ],
          source: 'ayah-topics.db',
        ),
      ));
    }

    for (final match in similarAyahs) {
      tiles.add(_researchRecordTile(
        title: 'موضع ${match.matchedVerseKey}',
        subtitle: 'الكلمات المتطابقة: ${match.matchedWordsCount} • ${match.hasValidPercentage ? 'التغطية ${match.coverage}%' : 'درجة المطابقة ${match.score}'}',
        record: ReaderDatabaseRecord(
          category: 'آية متشابهة',
          title: 'موضع ${match.matchedVerseKey}',
          subtitle: 'مرجع التشابه للآية ${match.verseKey}',
          fields: [
            ReaderDatabaseRecordField(label: 'الآية الأصلية', value: match.verseKey),
            ReaderDatabaseRecordField(label: 'الآية المشابهة', value: match.matchedVerseKey),
            ReaderDatabaseRecordField(label: 'عدد الكلمات المتطابقة', value: match.matchedWordsCount.toString()),
            ReaderDatabaseRecordField(
              label: match.hasValidPercentage ? 'التغطية' : 'قيمة التغطية المسجلة',
              value: match.hasValidPercentage ? '${match.coverage}%' : match.coverage.toString(),
            ),
            ReaderDatabaseRecordField(label: 'درجة المطابقة', value: match.score.toString()),
            if (match.matchedWordsRange.trim().isNotEmpty)
              ReaderDatabaseRecordField(label: 'نطاق الكلمات المتطابقة', value: match.matchedWordsRange),
          ],
          source: 'ayah-matching.db',
        ),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'بيانات الآية من قواعد البحث',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ...tiles,
      ],
    );
  }

  Widget _researchRecordTile({
    required String title,
    required String subtitle,
    required ReaderDatabaseRecord record,
  }) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_left_rounded),
        onTap: () => unawaited(_showResearchRecord(record)),
      );

  Future<void> _copyReaderText(
    String value, {
    required String successMessage,
  }) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (mounted) _showMessage(successMessage);
    } catch (_) {
      if (mounted) _showMessage('تعذر نسخ النص');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }


}

class _LoadingState extends StatelessWidget {
  const _LoadingState({this.progress});

  final double? progress;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                const Text('تجهيز بيانات المصحف للاستخدام دون إنترنت'),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: progress),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  Text('${(progress! * 100).round()}%'),
                ],
                const SizedBox(height: 8),
                const Text(
                  'يتم تنزيل الصفحات كاملة لأول مرة من إصدار Quran.ws الرسمي.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 16),
                Text(
                  'تعذر تحميل بيانات المصحف',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'تحقق من اتصال الإنترنت ثم أعد المحاولة. يحتاج إصدار الويب إلى اتصال لتحميل صفحات المصحف.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('تفاصيل تقنية'),
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          error.toString(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      );
}


class _ReaderToolbar extends StatelessWidget {
  const _ReaderToolbar({
    required this.ink,
    required this.onSettings,
    required this.onCalendar,
    required this.onSearch,
    required this.onMenu,
    required this.onTajweed,
    required this.tajweedEnabled,
    required this.onMemorization,
  });

  final Color ink;
  final VoidCallback onSettings;
  final VoidCallback onCalendar;
  final VoidCallback onSearch;
  final VoidCallback onMenu;
  final VoidCallback onTajweed;
  final bool tajweedEnabled;
  final VoidCallback onMemorization;

  Widget _action({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) => IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, color: color ?? ink, size: 22),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _action(tooltip: 'الإعدادات', icon: Icons.settings_outlined, onPressed: onSettings),
                      _action(tooltip: 'ورد اليوم', icon: Icons.calendar_month_outlined, onPressed: onCalendar),
                      _action(tooltip: 'بحث', icon: Icons.search_rounded, onPressed: onSearch),
                      _action(
                        tooltip: tajweedEnabled ? 'إيقاف ألوان التجويد' : 'تفعيل ألوان التجويد',
                        icon: Icons.palette_outlined,
                        onPressed: onTajweed,
                        color: tajweedEnabled ? ink : ink.withValues(alpha: .4),
                      ),
                      _action(tooltip: 'التدريب على الحفظ', icon: Icons.psychology_outlined, onPressed: onMemorization),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _action(tooltip: 'الفهرس والتنقل', icon: Icons.toc_rounded, onPressed: onMenu),
            ],
          ),
        ),
      );
}

class _ReaderControls extends StatelessWidget {
  const _ReaderControls({
    required this.ink,
    required this.paper,
    required this.pageNumber,
    required this.onPageChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onPlay,
  });

  final Color ink;
  final Color paper;
  final int pageNumber;
  final ValueChanged<double> onPageChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Container(
        color: paper,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onPlay,
                child: SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle_outline_rounded,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          size: 25),
                      const SizedBox(width: 10),
                      Text(
                        'تشغيل التلاوة',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  tooltip: 'الصفحة السابقة',
                  constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                  onPressed: pageNumber > 1 ? onPrevious : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: ink,
                      inactiveTrackColor: Theme.of(context).colorScheme.outlineVariant,
                      thumbColor: ink,
                      overlayColor: ink.withValues(alpha: .12),
                      trackHeight: 5,
                    ),
                    child: Slider(
                      min: 1,
                      max: 604,
                      divisions: 603,
                      value: pageNumber.toDouble(),
                      onChanged: (_) {},
                      onChangeEnd: onPageChanged,
                    ),
                  ),
                ),
                SizedBox(
                  width: 58,
                  child: Text(
                    '${_arabicNumber(pageNumber)} / ٦٠٤',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: 'الصفحة التالية',
                  constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                  onPressed: pageNumber < 604 ? onNext : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
              ],
            ),
          ],
        ),
      );
}
