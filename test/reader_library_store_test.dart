import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/reader_library_store.dart';
import 'package:momken_quran/data/reader_preferences.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('OLED black preference persists and defaults to disabled', () async {
    expect(await ReaderPreferences.loadOledBlack(), isFalse);
    await ReaderPreferences.saveOledBlack(true);
    expect(await ReaderPreferences.loadOledBlack(), isTrue);
    await ReaderPreferences.saveOledBlack(false);
    expect(await ReaderPreferences.loadOledBlack(), isFalse);
  });

  test('reading warmth and dim levels persist within their valid ranges', () async {
    await ReaderPreferences.saveWarmth(.65);
    await ReaderPreferences.saveDim(.2);
    expect(await ReaderPreferences.loadWarmth(), closeTo(.65, .001));
    expect(await ReaderPreferences.loadDim(), closeTo(.2, .001));
    await ReaderPreferences.saveWarmth(3);
    await ReaderPreferences.saveDim(-1);
    expect(await ReaderPreferences.loadWarmth(), 1);
    expect(await ReaderPreferences.loadDim(), 0);
  });

  test('theme mode preference persists across launches', () async {
    expect(await ReaderPreferences.loadThemeMode(), ThemeMode.system);
    await ReaderPreferences.saveThemeMode(ThemeMode.dark);
    expect(await ReaderPreferences.loadThemeMode(), ThemeMode.dark);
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

  test('malformed entries and unknown library kinds are skipped individually', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'reader.library.entries.v1',
      '''
      [
        {"id":"favorite:1:1","kind":"favorite","surah":1,"ayah":1,"page":1,"text":"صحيح","note":"","createdAt":"2027-01-01T00:00:00.000Z"},
        {"id":"future:1:2","kind":"futureKind","surah":1,"ayah":2,"page":1,"text":"نوع غير معروف","createdAt":"2027-01-01T00:00:00.000Z"},
        {"id":"broken:1:3","kind":"note","surah":1,"ayah":3,"page":1,"text":"تاريخ فاسد","createdAt":"not-a-date"}
      ]
      ''',
    );

    final entries = await ReaderLibraryStore.entries();
    expect(entries, hasLength(1));
    expect(entries.single.id, 'favorite:1:1');
    expect(entries.single.text, 'صحيح');
  });

}
