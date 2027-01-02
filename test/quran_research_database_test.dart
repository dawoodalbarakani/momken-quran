import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/quran_research_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late QuranResearchDatabase research;

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('momken-quran-research-');
    research = QuranResearchDatabase(
      factory: databaseFactoryFfi,
      directoryProvider: () async => directory,
    );
  });

  tearDown(() async {
    await research.close();
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  test('looks up exact word lemma, root and stem by QVP word location', () async {
    final details = await research.lookupWord(1, 1, 1);

    expect(details, isNotNull);
    expect(details!.lemma, isNotEmpty);
    expect(details.root, isNotEmpty);
    expect(details.stem, isNotEmpty);
  });

  test('loads ayah morphology, themes, topics and similar-ayah records', () async {
    final morphology = await research.lookupAyahMorphology(1, 1);
    final themes = await research.findThemesForAyah(1, 1);
    final topics = await research.findTopicsForAyah(1, 1);
    final matches = await research.findSimilarAyahs(9, 129);

    expect(
      [morphology.lemmas, morphology.roots, morphology.stems]
          .any((value) => value != null && value.isNotEmpty),
      isTrue,
    );
    expect(themes, isA<List<AyahThemeRecord>>());
    expect(topics, isA<List<QuranTopicRecord>>());
    expect(matches, isNotEmpty);
    final anomalous = matches.firstWhere(
      (match) => match.matchedVerseKey == '27:26',
    );
    expect(anomalous.hasValidPercentage, isFalse);
    expect(anomalous.coverage, greaterThan(100));
  });

  test('bundles and opens all nine databases as read-only assets', () async {
    for (final name in QuranResearchDatabase.databaseNames) {
      expect(name.endsWith('.db'), isTrue);
    }
    await research.lookupWord(1, 1, 1);
    await research.lookupAyahMorphology(1, 1);
    await research.findSimilarAyahs(9, 129);
    await research.findThemesForAyah(1, 1);
    await research.findTopicsForAyah(1, 1);

    final copied = directory
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.db'))
        .toList();
    expect(copied, hasLength(9));
  });
}
