import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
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

  bool _initializing = true;
  bool _loadingPage = false;
  int _pageNumber = 1;
  int _wordHighlight = 0;
  double? _pointerStartX;
  double? _pointerStartY;

  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    ));
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    QvpEngine? engine;
    QvpAtlas? atlas;
    QvpPage? page;
    try {
      engine = kIsWeb ? await QvpEngine.initWeb() : QvpEngine.open();
      atlas = await _repository.loadAtlas(engine);
      page = await _repository.loadPage(engine, 1);
      if (!mounted) {
        page.dispose();
        atlas.dispose();
        engine.dispose();
        return;
      }
      setState(() {
        _engine = engine;
        _atlas = atlas;
        _page = page;
        _initializing = false;
      });
    } catch (error) {
      page?.dispose();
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

    try {
      final next = await _repository.loadPage(engine, target);
      if (!mounted) {
        next.dispose();
        return;
      }

      final previous = _page;
      setState(() {
        _page = next;
        _pageNumber = target;
        _loadingPage = false;
      });

      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          previous.dispose();
        });
      }
      _view.fit();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingPage = false;
        _error = error;
      });
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    _pointerStartX = event.position.dx;
    _pointerStartY = event.position.dy;
  }

  void _handlePointerUp(PointerUpEvent event) {
    final startX = _pointerStartX;
    final startY = _pointerStartY;
    _pointerStartX = null;
    _pointerStartY = null;
    if (startX == null || startY == null || _loadingPage || _page == null) {
      return;
    }

    final dx = event.position.dx - startX;
    final dy = event.position.dy - startY;

    // Mushaf pages advance from right to left: swipe left for the next page.
    if (dx.abs() < 56 || dx.abs() < dy.abs() * 1.25) return;
    if (dx < 0) {
      unawaited(_loadPage(_pageNumber + 1));
    } else {
      unawaited(_loadPage(_pageNumber - 1));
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
    _atlas?.dispose();
    _engine?.dispose();
    _view.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paper = isDark ? const Color(0xFF20231F) : const Color(0xFFF8F1E3);
    final ink = isDark ? const Color(0xFFECE7DC) : const Color(0xFF176B45);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: paper,
        body: SafeArea(
          child: Column(
            children: [
              _ReaderToolbar(
                ink: ink,
                onSettings: () => _showMessage('إعدادات المصحف'),
                onCalendar: () => _showMessage('الفهرس والتقويم'),
                onSearch: () => _showSearch(),
                onMenu: () => _showMessage('قائمة السور والأجزاء'),
              ),
              Expanded(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: _handlePointerDown,
                  onPointerUp: _handlePointerUp,
                  child: _initializing
                      ? const _LoadingState()
                      : _error != null
                          ? _ErrorState(error: _error!, onRetry: _retry)
                          : page == null
                              ? const _LoadingState()
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    QvpPageView(
                                      page: page,
                                      controller: _view,
                                      layout: const QvpViewLayout(
                                        padTop: 0,
                                        padBottom: 0,
                                        padSide: 0,
                                      ),
                                      paper: paper,
                                      defaultInk: isDark
                                          ? const Color(0xFFECE7DC)
                                          : const Color(0xFF24201B),
                                      onWordTap: (word, hit) {
                                        if (_wordHighlight != 0) {
                                          page.removeHighlight(_wordHighlight);
                                        }
                                        _wordHighlight = page.highlight(
                                          T.word(word.index),
                                          const QvpHighlightStyle(
                                            mode: 'band',
                                            band: 0x33176B52,
                                            ms: 180,
                                            layer: QvpLayer.selection,
                                          ),
                                        );
                                      },
                                      onDecorationTap: (decoration, hit) {},
                                    ),
                                    if (_loadingPage)
                                      const Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        child: LinearProgressIndicator(minHeight: 2),
                                      ),
                                  ],
                                ),
                ),
              ),
              _ReaderControls(
                ink: ink,
                paper: paper,
                pageNumber: _pageNumber,
                onPageChanged: (value) => unawaited(_loadPage(value.round())),
                onPlay: () => _showMessage('تشغيل التلاوة الصوتية قيد الإعداد'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showSearch() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث في القرآن الكريم'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'اكتب كلمة للبحث'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showMessage('سيتم تفعيل البحث النصي في مرحلة لاحقة');
            },
            child: const Text('بحث'),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(),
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
                const Text(
                  'تعذر تحميل بيانات المصحف',
                  style: TextStyle(fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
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
  });

  final Color ink;
  final VoidCallback onSettings;
  final VoidCallback onCalendar;
  final VoidCallback onSearch;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                IconButton(onPressed: onSettings, icon: Icon(Icons.settings, color: ink, size: 28), tooltip: 'الإعدادات'),
                const SizedBox(width: 12),
                IconButton(onPressed: onCalendar, icon: Icon(Icons.calendar_month_outlined, color: ink, size: 28), tooltip: 'الفهرس'),
                const SizedBox(width: 8),
                IconButton(onPressed: onSearch, icon: Icon(Icons.search, color: ink, size: 32), tooltip: 'بحث'),
              ]),
              IconButton(onPressed: onMenu, icon: Icon(Icons.format_list_bulleted, color: ink, size: 30), tooltip: 'القائمة'),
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
    required this.onPlay,
  });

  final Color ink;
  final Color paper;
  final int pageNumber;
  final ValueChanged<double> onPageChanged;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) => Container(
        color: paper,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: const Color(0xFFF2E9DC),
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onPlay,
                child: SizedBox(
                  height: 58,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: ink, size: 38),
                      const SizedBox(width: 22),
                      Icon(Icons.keyboard_arrow_down, color: ink, size: 22),
                      const SizedBox(width: 6),
                      Text('علي جابر', style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.menu_book_outlined, color: ink, size: 25),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: ink,
                      inactiveTrackColor: const Color(0xFFE4D9C9),
                      thumbColor: ink,
                      overlayColor: ink.withValues(alpha: 0.12),
                      trackHeight: 8,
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
                  width: 34,
                  child: Column(
                    children: [
                      Icon(Icons.undo_rounded, color: ink, size: 25),
                      Text('$pageNumber', style: TextStyle(color: ink, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
