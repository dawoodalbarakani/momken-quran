import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/reader_library_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saved library entries persist and can be filtered by type', () async {
    final now = DateTime.utc(2027, 1, 1);
    final favorite = ReaderLibraryEntry(
      id: ReaderLibraryStore.entryId(ReaderLibraryKind.favorite, 1, 2),
      kind: ReaderLibraryKind.favorite,
      surah: 1,
      ayah: 2,
      page: 1,
      text: 'نص اختباري',
      createdAt: now,
    );
    final note = ReaderLibraryEntry(
      id: ReaderLibraryStore.entryId(ReaderLibraryKind.note, 1, 2),
      kind: ReaderLibraryKind.note,
      surah: 1,
      ayah: 2,
      page: 1,
      text: 'نص اختباري',
      note: 'ملاحظة خاصة',
      createdAt: now,
    );

    await ReaderLibraryStore.save(favorite);
    await ReaderLibraryStore.save(note);

    expect((await ReaderLibraryStore.entries()).length, 2);
    expect((await ReaderLibraryStore.entries(kind: ReaderLibraryKind.favorite)).single.id,
        favorite.id);
    expect((await ReaderLibraryStore.entries(kind: ReaderLibraryKind.note)).single.note,
        'ملاحظة خاصة');
  });

  test('saving the same library key replaces it and remove deletes it', () async {
    final first = ReaderLibraryEntry(
      id: ReaderLibraryStore.entryId(ReaderLibraryKind.favorite, 2, 5),
      kind: ReaderLibraryKind.favorite,
      surah: 2,
      ayah: 5,
      page: 2,
      text: 'قديم',
      createdAt: DateTime.utc(2027, 1, 1),
    );
    final updated = ReaderLibraryEntry(
      id: first.id,
      kind: first.kind,
      surah: first.surah,
      ayah: first.ayah,
      page: first.page,
      text: 'محدّث',
      createdAt: DateTime.utc(2027, 1, 2),
    );

    await ReaderLibraryStore.save(first);
    await ReaderLibraryStore.save(updated);
    expect((await ReaderLibraryStore.entries()).single.text, 'محدّث');

    await ReaderLibraryStore.remove(first.id);
    expect(await ReaderLibraryStore.entries(), isEmpty);
  });

  test('reading position is persisted and constrained to valid Mushaf pages', () async {
    await ReaderLibraryStore.saveLastPage(220);
    expect(await ReaderLibraryStore.lastPage(), 220);

    await ReaderLibraryStore.saveLastPage(900);
    expect(await ReaderLibraryStore.lastPage(), 604);
  });
}
