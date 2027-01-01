typedef QvpAyahPageBounds = ({(int, int) first, (int, int) last});

/// Returns the consecutive pages that contain all fragments of one ayah.
///
/// QVP's atlas maps an ayah to its first page. A continuation page repeats that
/// ayah as the first ayah in its page range. Stop as soon as the next page starts
/// at a different ayah; never guess from neighbouring page numbers alone.
List<int> qvpPagesForAyah({
  required int firstPage,
  required int totalPages,
  required int surah,
  required int ayah,
  required QvpAyahPageBounds? Function(int page) pageRange,
}) {
  if (firstPage < 1 || firstPage > totalPages || totalPages < 1) {
    return const [];
  }

  final target = (surah, ayah);
  final pages = <int>[];
  for (var page = firstPage; page <= totalPages && pages.length < 3; page++) {
    final bounds = pageRange(page);
    if (bounds == null) break;
    if (page != firstPage && bounds.first != target) break;

    pages.add(page);
    if (bounds.last != target) break;
  }
  return List.unmodifiable(pages);
}
