import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/qvp_passage_pages.dart';

void main() {
  test('keeps an ayah on its first page when the next page starts later', () {
    final pages = qvpPagesForAyah(
      firstPage: 10,
      totalPages: 604,
      surah: 2,
      ayah: 255,
      pageRange: (page) => switch (page) {
        10 => (first: (2, 250), last: (2, 260)),
        11 => (first: (2, 261), last: (2, 270)),
        _ => null,
      },
    );
    expect(pages, [10]);
  });

  test('includes consecutive pages when an ayah continues at the page start', () {
    final pages = qvpPagesForAyah(
      firstPage: 10,
      totalPages: 604,
      surah: 2,
      ayah: 255,
      pageRange: (page) => switch (page) {
        10 => (first: (2, 250), last: (2, 255)),
        11 => (first: (2, 255), last: (2, 260)),
        12 => (first: (2, 261), last: (2, 270)),
        _ => null,
      },
    );
    expect(pages, [10, 11]);
  });

  test('supports a surah boundary and does not include the next ayah', () {
    final pages = qvpPagesForAyah(
      firstPage: 1,
      totalPages: 604,
      surah: 1,
      ayah: 7,
      pageRange: (page) => switch (page) {
        1 => (first: (1, 1), last: (1, 7)),
        2 => (first: (2, 1), last: (2, 5)),
        _ => null,
      },
    );
    expect(pages, [1]);
  });

  test('rejects an invalid first page or missing atlas range', () {
    expect(
      qvpPagesForAyah(
        firstPage: 0,
        totalPages: 604,
        surah: 1,
        ayah: 1,
        pageRange: (_) => (first: (1, 1), last: (1, 7)),
      ),
      isEmpty,
    );
    expect(
      qvpPagesForAyah(
        firstPage: 3,
        totalPages: 604,
        surah: 1,
        ayah: 1,
        pageRange: (_) => null,
      ),
      isEmpty,
    );
  });
}
