import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:momken_quran/data/qvp_data_repository.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MomkenQuranApp());
}

class MomkenQuranApp extends StatelessWidget {
  const MomkenQuranApp({super.key});
  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B52);
    return MaterialApp(
      title: 'مصحف ممكن',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark)),
      themeMode: ThemeMode.system,
      home: const MushafReaderScreen(),
    );
  }
}

class MushafReaderScreen extends StatefulWidget {
  const MushafReaderScreen({super.key});
  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  final _repository = QvpDataRepository();
  final _view = QvpViewController();
  QvpEngine? _engine;
  QvpAtlas? _atlas;
  QvpPage? _page;
  Object? _error;
  String? _selectedWord;
  bool _initializing = true;
  bool _loadingPage = false;
  int _pageNumber = 1;
  int _wordHighlight = 0;

  @override
  void initState() { super.initState(); unawaited(_initialize()); }

  Future<void> _initialize() async {
    QvpEngine? engine;
    QvpAtlas? atlas;
    QvpPage? page;
    try {
      engine = kIsWeb ? await QvpEngine.initWeb() : QvpEngine.open();
      atlas = await _repository.loadAtlas(engine);
      page = await _repository.loadPage(engine, 1);
      if (!mounted) { page.dispose(); atlas.dispose(); engine.dispose(); return; }
      setState(() { _engine = engine; _atlas = atlas; _page = page; _initializing = false; });
    } catch (error) {
      page?.dispose(); atlas?.dispose(); engine?.dispose();
      if (!mounted) return;
      setState(() { _error = error; _initializing = false; });
    }
  }

  Future<void> _loadPage(int target) async {
    final engine = _engine;
    if (engine == null || _loadingPage || target < 1 || target > 604) return;
    setState(() { _loadingPage = true; _selectedWord = null; });
    try {
      final next = await _repository.loadPage(engine, target);
      if (!mounted) { next.dispose(); return; }
      final previous = _page;
      _wordHighlight = 0;
      setState(() { _page = next; _pageNumber = target; _loadingPage = false; });
      if (previous != null) WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      _view.fit();
    } catch (error) {
      if (!mounted) return;
      setState(() { _loadingPage = false; _error = error; });
    }
  }

  void _retry() {
    if (_engine == null) {
      setState(() { _initializing = true; _error = null; });
      unawaited(_initialize());
    } else {
      setState(() => _error = null);
      unawaited(_loadPage(_pageNumber));
    }
  }

  @override
  void dispose() {
    _page?.dispose();
    _atlas?.dispose();
    _engine?.dispose();
    _view.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مصحف ممكن', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('مصحف المدينة · رواية حفص', style: TextStyle(fontSize: 12)),
          ]),
          actions: [IconButton(tooltip: 'إعادة ضبط التكبير', onPressed: page == null ? null : _view.fit, icon: const Icon(Icons.fit_screen))],
        ),
        body: SafeArea(child: Column(children: [
          if (_loadingPage) const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _initializing
              ? const _LoadingState()
              : _error != null
                  ? _ErrorState(error: _error!, onRetry: _retry)
                  : page == null
                      ? const _LoadingState()
                      : Center(child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                            child: QvpPageView(
                              page: page,
                              controller: _view,
                              layout: const QvpViewLayout(padTop: 18, padBottom: 18, padSide: 12),
                              paper: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF20231F) : const Color(0xFFFFFDF7),
                              defaultInk: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFECE7DC) : const Color(0xFF24201B),
                              onWordTap: (word, hit) {
                                if (_wordHighlight != 0) page.removeHighlight(_wordHighlight);
                                setState(() => _selectedWord = word.text);
                                _wordHighlight = page.highlight(T.word(word.index), const QvpHighlightStyle(mode: 'band', band: 0x33176B52, ms: 180, layer: QvpLayer.selection));
                              },
                              onDecorationTap: (decoration, hit) {
                                if (decoration.ayah > 0) setState(() => _selectedWord = 'الآية ' + decoration.surah.toString() + ':' + decoration.ayah.toString());
                              },
                            ),
                          ),
                        ))),
          _ReaderFooter(
            pageNumber: _pageNumber,
            selectedWord: _selectedWord,
            canGoBack: page != null && _pageNumber > 1 && !_loadingPage,
            canGoForward: page != null && _pageNumber < 604 && !_loadingPage,
            onPrevious: () => _loadPage(_pageNumber - 1),
            onNext: () => _loadPage(_pageNumber + 1),
          ),
        ])),
      ),
    );
  }
}

class _ReaderFooter extends StatelessWidget {
  const _ReaderFooter({required this.pageNumber, required this.selectedWord, required this.canGoBack, required this.canGoForward, required this.onPrevious, required this.onNext});
  final int pageNumber;
  final String? selectedWord;
  final bool canGoBack, canGoForward;
  final VoidCallback onPrevious, onNext;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 2,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (selectedWord != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(selectedWord!, maxLines: 1, overflow: TextOverflow.ellipsis)),
          Row(children: [
            IconButton(tooltip: 'الصفحة السابقة', onPressed: canGoBack ? onPrevious : null, icon: const Icon(Icons.chevron_right)),
            Expanded(child: Text('صفحة $pageNumber من 604', textAlign: TextAlign.center, style: theme.textTheme.titleSmall)),
            IconButton(tooltip: 'الصفحة التالية', onPressed: canGoForward ? onNext : null, icon: const Icon(Icons.chevron_left)),
          ]),
        ]),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) => const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    CircularProgressIndicator(), SizedBox(height: 16), Text('جارٍ تحميل بيانات المصحف والتحقق منها...'),
  ]));
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 48),
        const SizedBox(height: 16),
        const Text('تعذر تحميل بيانات المصحف', style: TextStyle(fontSize: 20), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        SelectableText(error.toString(), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
      ]),
    ),
  ));
}
