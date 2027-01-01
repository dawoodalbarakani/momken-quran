import 'package:flutter/material.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

import '../data/qvp_data_repository.dart';
import '../data/qvp_passage_pages.dart';

/// A compact, responsive vector preview of one complete ayah, painted by QVP.
class ReaderAyahPassagePreview extends StatefulWidget {
  const ReaderAyahPassagePreview({
    super.key,
    required this.engine,
    required this.atlas,
    required this.repository,
    required this.currentPage,
    required this.surah,
    required this.ayah,
    required this.ink,
    this.ornaments,
    this.dark = false,
    this.tajweed,
    this.tajweedEnabled = false,
  });

  final QvpEngine engine;
  final QvpAtlas atlas;
  final QvpDataRepository repository;
  final QvpPage currentPage;
  final int surah;
  final int ayah;
  final Color ink;
  final QvpOrnaments? ornaments;
  final bool dark;
  final QvpTajweed? tajweed;
  final bool tajweedEnabled;

  @override
  State<ReaderAyahPassagePreview> createState() =>
      _ReaderAyahPassagePreviewState();
}

class _ReaderAyahPassagePreviewState extends State<ReaderAyahPassagePreview> {
  Map<int, QvpPage> _pages = const {};
  QvpPassage? _passage;
  bool _loading = true;
  bool _hasTajweedLetters = false;
  String? _error;

  @override
  void didUpdateWidget(covariant ReaderAyahPassagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.dark != widget.dark ||
            !identical(oldWidget.ornaments, widget.ornaments)) &&
        _passage != null &&
        widget.ornaments != null) {
      try {
        _passage!.dress(
          widget.ornaments!,
          QvpDressSpec(style: QvpDataRepository.mushaf, dark: widget.dark),
        );
      } catch (error) {
        debugPrint('Could not update QVP passage ornament palette: $error');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final firstPage = widget.atlas.pageOf(widget.surah, widget.ayah);
    if (firstPage == null) {
      _finishWithError();
      return;
    }

    final pageNumbers = qvpPagesForAyah(
      firstPage: firstPage,
      totalPages: widget.atlas.pages,
      surah: widget.surah,
      ayah: widget.ayah,
      pageRange: widget.atlas.pageRange,
    );
    if (pageNumbers.isEmpty) {
      _finishWithError();
      return;
    }

    final loaded = <int, QvpPage>{};
    QvpPassage? passage;
    try {
      for (final number in pageNumbers) {
        QvpPage page;
        if (widget.currentPage.page == number) {
          page = widget.currentPage;
        } else {
          page = await widget.repository.loadPage(widget.engine, number);
          try {
            await widget.repository.attachLetters(page, number);
          } catch (_) {
            // The preview remains useful without optional letter geometry.
          }
          if (widget.tajweedEnabled &&
              widget.tajweed != null &&
              page.hasLetters()) {
            page.styleTajweed(widget.tajweed!);
          }
        }
        loaded[number] = page;
      }

      passage = QvpPassage.load(
        [for (final number in pageNumbers) loaded[number]!],
        widget.surah,
        widget.ayah,
      );
      final ornaments = widget.ornaments;
      if (ornaments != null) {
        passage.dress(
          ornaments,
          QvpDressSpec(style: QvpDataRepository.mushaf, dark: widget.dark),
        );
      }
      final allPagesHaveLetters = loaded.values.every((page) => page.hasLetters());
      final showTajweed = widget.tajweedEnabled &&
          widget.tajweed != null &&
          allPagesHaveLetters;
      if (!mounted) {
        passage.dispose();
        _disposeExtraPages(loaded);
        return;
      }
      setState(() {
        _pages = Map.unmodifiable(loaded);
        _passage = passage;
        _hasTajweedLetters = showTajweed;
        _loading = false;
      });
    } catch (error) {
      passage?.dispose();
      _disposeExtraPages(loaded);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  void _finishWithError() {
    if (!mounted) return;
    setState(() {
      _error = 'لا تتوفر بيانات كافية لمعاينة هذه الآية.';
      _loading = false;
    });
  }

  void _disposeExtraPages(Map<int, QvpPage> pages) {
    for (final page in pages.values) {
      if (!identical(page, widget.currentPage)) page.dispose();
    }
  }

  @override
  void dispose() {
    _passage?.dispose();
    _disposeExtraPages(_pages);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final passage = _passage;
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_error != null || passage == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'معاينة QVP غير متاحة لهذا الموضع حاليًا.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        final layout = passage.layout(QvpPassageSpec(
          width: width,
          scale: 20 / passage.lineSpacing,
          padding: 5,
          lineSpacing: 1.12,
          align: QvpPassageAlign.justified,
        ));
        if (layout == null || layout.height <= 0) {
          return const SizedBox.shrink();
        }
        final draws = _hasTajweedLetters
            ? passage.styledDrawList(_pages.values.toList(growable: false))
            : null;
        return CustomPaint(
          size: Size(width, layout.height),
          painter: _ReaderPassagePainter(
            layout: layout,
            pages: _pages,
            ink: widget.ink,
            draws: draws,
            pageColors: _hasTajweedLetters,
          ),
        );
      },
    );
  }
}

class _ReaderPassagePainter extends CustomPainter {
  const _ReaderPassagePainter({
    required this.layout,
    required this.pages,
    required this.ink,
    required this.draws,
    required this.pageColors,
  });

  final QvpPassageLayout layout;
  final Map<int, QvpPage> pages;
  final Color ink;
  final List<QvpPassageDraw>? draws;
  final bool pageColors;

  @override
  void paint(Canvas canvas, Size size) {
    paintPassage(
      canvas,
      layout,
      pages,
      ink,
      draws: draws,
      pageColors: pageColors,
    );
  }

  @override
  bool shouldRepaint(covariant _ReaderPassagePainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.ink != ink ||
      oldDelegate.pageColors != pageColors ||
      !identical(oldDelegate.pages, pages);
}
