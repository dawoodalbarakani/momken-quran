import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Read-only access to the nine bundled Quran research databases.
///
/// Quran text and rendering remain owned by QVP/Quran Engine. This repository
/// only exposes metadata and research references indexed by verse/word keys.
class QuranResearchDatabase {
  QuranResearchDatabase({
    DatabaseFactory? factory,
    Future<Directory> Function()? directoryProvider,
  })  : _factory = factory,
        _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  static const databaseNames = <String>[
    'ayah-lemma.db',
    'ayah-root.db',
    'ayah-stem.db',
    'ayah-matching.db',
    'ayah-themes.db',
    'ayah-topics.db',
    'word-lemma.db',
    'word-root.db',
    'word-stem.db',
  ];

  final DatabaseFactory? _factory;
  final Future<Directory> Function() _directoryProvider;
  final Map<String, Future<Database>> _opened = {};

  Future<Database> _open(String name) {
    if (!databaseNames.contains(name)) {
      throw ArgumentError.value(name, 'name', 'Unknown Quran research database');
    }
    return _opened.putIfAbsent(name, () => _copyAndOpen(name));
  }

  Future<Database> _copyAndOpen(String name) async {
    final directory = await _directoryProvider();
    await directory.create(recursive: true);
    final target = File('${directory.path}/momken_quran_$name');
    final asset = await rootBundle.load('assets/databases/$name');
    final bytes = asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes);
    final expectedDigest = sha256.convert(bytes).toString();

    var shouldCopy = !await target.exists();
    if (!shouldCopy) {
      final currentDigest = sha256.convert(await target.readAsBytes()).toString();
      shouldCopy = currentDigest != expectedDigest;
    }
    if (shouldCopy) {
      final staged = File('${target.path}.new');
      await staged.writeAsBytes(bytes, flush: true);
      if (await target.exists()) await target.delete();
      await staged.rename(target.path);
    }

    return (_factory ?? databaseFactory).openDatabase(
      target.path,
      options: OpenDatabaseOptions(readOnly: true, singleInstance: true),
    );
  }

  Future<ResearchWordDetails?> lookupWord(int surah, int ayah, int word) async {
    if (surah < 1 || surah > 114 || ayah < 1 || word < 1) {
      throw RangeError('Invalid Quran word location: $surah:$ayah:$word');
    }
    final location = '$surah:$ayah:$word';
    final lemmaDb = await _open('word-lemma.db');
    final rootDb = await _open('word-root.db');
    final stemDb = await _open('word-stem.db');

    final lemmaRows = await lemmaDb.rawQuery(
      'SELECT l.text FROM lemma_words w JOIN lemmas l ON l.id = w.lemma_id WHERE w.word_location = ? LIMIT 1',
      [location],
    );
    final rootRows = await rootDb.rawQuery(
      'SELECT r.arabic_trilateral FROM root_words w JOIN roots r ON r.id = w.root_id WHERE w.word_location = ? LIMIT 1',
      [location],
    );
    final stemRows = await stemDb.rawQuery(
      'SELECT s.text FROM stem_words w JOIN stems s ON s.id = w.stem_id WHERE w.word_location = ? LIMIT 1',
      [location],
    );

    final lemma = _stringValue(lemmaRows, 'text');
    final root = _stringValue(rootRows, 'arabic_trilateral');
    final stem = _stringValue(stemRows, 'text');
    if (lemma == null && root == null && stem == null) return null;
    return ResearchWordDetails(lemma: lemma, root: root, stem: stem);
  }

  Future<ResearchAyahMorphology> lookupAyahMorphology(
    int surah,
    int ayah,
  ) async {
    final key = _verseKey(surah, ayah);
    final lemmaDb = await _open('ayah-lemma.db');
    final rootDb = await _open('ayah-root.db');
    final stemDb = await _open('ayah-stem.db');
    final lemmas = await lemmaDb.query('lemmas',
        columns: ['text'], where: 'verse_key = ?', whereArgs: [key], limit: 1);
    final roots = await rootDb.query('roots',
        columns: ['text'], where: 'verse_key = ?', whereArgs: [key], limit: 1);
    final stems = await stemDb.query('stems',
        columns: ['text'], where: 'verse_key = ?', whereArgs: [key], limit: 1);
    return ResearchAyahMorphology(
      lemmas: _stringValue(lemmas, 'text'),
      roots: _stringValue(roots, 'text'),
      stems: _stringValue(stems, 'text'),
    );
  }

  Future<List<SimilarAyahMatch>> findSimilarAyahs(
    int surah,
    int ayah,
  ) async {
    final db = await _open('ayah-matching.db');
    final rows = await db.query(
      'similar_ayahs',
      where: 'verse_key = ?',
      whereArgs: [_verseKey(surah, ayah)],
      orderBy: 'score DESC',
    );
    return rows.map(SimilarAyahMatch.fromRow).toList(growable: false);
  }

  Future<List<AyahThemeRecord>> findThemesForAyah(
    int surah,
    int ayah,
  ) async {
    final db = await _open('ayah-themes.db');
    final rows = await db.query(
      'themes',
      where: 'surah_number = ? AND ayah_from <= ? AND ayah_to >= ?',
      whereArgs: [surah, ayah, ayah],
      orderBy: 'total_ayahs ASC',
    );
    return rows.map(AyahThemeRecord.fromRow).toList(growable: false);
  }

  Future<List<QuranTopicRecord>> findTopicsForAyah(
    int surah,
    int ayah,
  ) async {
    final db = await _open('ayah-topics.db');
    final rows = await db.query('topics');
    final key = _verseKey(surah, ayah);
    final matches = <QuranTopicRecord>[];
    for (final row in rows) {
      final rawAyahs = row['ayahs']?.toString();
      if (rawAyahs == null || rawAyahs.isEmpty) continue;
      if (_containsVerseKey(rawAyahs, key)) {
        matches.add(QuranTopicRecord.fromRow(row));
      }
    }
    return matches;
  }

  bool _containsVerseKey(String raw, String key) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.any((value) => _containsVerseKey(value.toString(), key));
      }
      if (decoded is Map) {
        return decoded.values.any((value) => _containsVerseKey(value.toString(), key));
      }
    } on FormatException {
      // Some exports store a delimited list instead of JSON.
    }
    return RegExp('(^|[^0-9])${RegExp.escape(key)}([^0-9]|\$)').hasMatch(raw);
  }

  String _verseKey(int surah, int ayah) {
    if (surah < 1 || surah > 114 || ayah < 1) {
      throw RangeError('Invalid Quran verse location: $surah:$ayah');
    }
    return '$surah:$ayah';
  }

  String? _stringValue(List<Map<String, Object?>> rows, String column) {
    if (rows.isEmpty) return null;
    final value = rows.first[column]?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  Future<void> close() async {
    final databases = await Future.wait(
      _opened.values.map((future) => future),
    );
    _opened.clear();
    for (final database in databases) {
      await database.close();
    }
  }
}

class ResearchWordDetails {
  const ResearchWordDetails({this.lemma, this.root, this.stem});
  final String? lemma;
  final String? root;
  final String? stem;
}

class ResearchAyahMorphology {
  const ResearchAyahMorphology({this.lemmas, this.roots, this.stems});
  final String? lemmas;
  final String? roots;
  final String? stems;
}

class SimilarAyahMatch {
  const SimilarAyahMatch({
    required this.verseKey,
    required this.matchedVerseKey,
    required this.matchedWordsCount,
    required this.coverage,
    required this.score,
    required this.matchedWordsRange,
  });

  factory SimilarAyahMatch.fromRow(Map<String, Object?> row) =>
      SimilarAyahMatch(
        verseKey: row['verse_key'].toString(),
        matchedVerseKey: row['matched_ayah_key'].toString(),
        matchedWordsCount: (row['matched_words_count'] as num).toInt(),
        coverage: (row['coverage'] as num).toInt(),
        score: (row['score'] as num).toInt(),
        matchedWordsRange: row['match_words_range']?.toString() ?? '',
      );

  final String verseKey;
  final String matchedVerseKey;
  final int matchedWordsCount;
  final int coverage;
  final int score;
  final String matchedWordsRange;

  /// Values above 100 are retained but must not be rendered as percentages.
  bool get hasValidPercentage => coverage >= 0 && coverage <= 100;
}

class AyahThemeRecord {
  const AyahThemeRecord({
    required this.theme,
    required this.surahNumber,
    required this.ayahFrom,
    required this.ayahTo,
    required this.keywords,
    required this.totalAyahs,
  });

  factory AyahThemeRecord.fromRow(Map<String, Object?> row) => AyahThemeRecord(
        theme: row['theme'].toString(),
        surahNumber: (row['surah_number'] as num).toInt(),
        ayahFrom: (row['ayah_from'] as num).toInt(),
        ayahTo: (row['ayah_to'] as num).toInt(),
        keywords: row['keywords']?.toString() ?? '',
        totalAyahs: (row['total_ayahs'] as num).toInt(),
      );

  final String theme;
  final int surahNumber;
  final int ayahFrom;
  final int ayahTo;
  final String keywords;
  final int totalAyahs;
}

class QuranTopicRecord {
  const QuranTopicRecord({
    required this.id,
    required this.name,
    this.arabicName,
    this.parentId,
    this.thematicParentId,
    this.ontologyParentId,
    this.description,
    this.wikiLink,
    this.thematic,
    this.ontology,
    this.relatedTopics,
  });

  factory QuranTopicRecord.fromRow(Map<String, Object?> row) => QuranTopicRecord(
        id: (row['topic_id'] as num).toInt(),
        name: row['name'].toString(),
        arabicName: row['arabic_name']?.toString().trim().isEmpty ?? true
            ? null
            : row['arabic_name'].toString(),
        parentId: (row['parent_id'] as num?)?.toInt(),
        thematicParentId: (row['thematic_parent_id'] as num?)?.toInt(),
        ontologyParentId: (row['ontology_parent_id'] as num?)?.toInt(),
        description: row['description']?.toString(),
        wikiLink: row['wiki_link']?.toString(),
        thematic: (row['thematic'] as num?)?.toInt(),
        ontology: (row['ontology'] as num?)?.toInt(),
        relatedTopics: row['related_topics']?.toString(),
      );

  final int id;
  final String name;
  final String? arabicName;
  final int? parentId;
  final int? thematicParentId;
  final int? ontologyParentId;
  final String? description;
  final String? wikiLink;
  final int? thematic;
  final int? ontology;
  final String? relatedTopics;
}
