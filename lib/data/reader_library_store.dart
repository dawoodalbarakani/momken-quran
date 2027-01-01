import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum ReaderLibraryKind { favorite, bookmark, note }

class ReaderLibraryEntry {
  const ReaderLibraryEntry({
    required this.id,
    required this.kind,
    required this.surah,
    required this.ayah,
    required this.page,
    required this.text,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final ReaderLibraryKind kind;
  final int surah;
  final int ayah;
  final int page;
  final String text;
  final String note;
  final DateTime createdAt;

  factory ReaderLibraryEntry.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final kindName = json['kind'];
    final surah = json['surah'];
    final ayah = json['ayah'];
    final page = json['page'];
    final createdAt = json['createdAt'];
    if (id is! String || id.isEmpty ||
        kindName is! String ||
        surah is! int || surah < 1 || surah > 114 ||
        ayah is! int || ayah < 1 ||
        page is! int || page < 1 || page > 604 ||
        createdAt is! String) {
      throw const FormatException('Invalid reader library entry');
    }
    ReaderLibraryKind? kind;
    for (final candidate in ReaderLibraryKind.values) {
      if (candidate.name == kindName) {
        kind = candidate;
        break;
      }
    }
    if (kind == null) {
      throw const FormatException('Unknown reader library kind');
    }
    final text = json['text'];
    final note = json['note'];
    if (text != null && text is! String || note != null && note is! String) {
      throw const FormatException('Invalid reader library text');
    }
    return ReaderLibraryEntry(
      id: id,
      kind: kind,
      surah: surah,
      ayah: ayah,
      page: page,
      text: text as String? ?? '',
      note: note as String? ?? '',
      createdAt: DateTime.parse(createdAt),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'kind': kind.name,
        'surah': surah,
        'ayah': ayah,
        'page': page,
        'text': text,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };
}

class ReaderLibraryStore {
  static const _entriesKey = 'reader.library.entries.v1';
  static const _lastPageKey = 'reader.progress.lastPage.v1';

  static String entryId(ReaderLibraryKind kind, int surah, int ayah) =>
      '${kind.name}:$surah:$ayah';

  static Future<List<ReaderLibraryEntry>> entries({
    ReaderLibraryKind? kind,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_entriesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      final all = <ReaderLibraryEntry>[];
      for (final value in decoded) {
        if (value is! Map) continue;
        try {
          all.add(ReaderLibraryEntry.fromJson(value.cast<String, Object?>()));
        } on FormatException {
          // Ignore a malformed record without hiding valid saved entries.
        } on TypeError {
          // Ignore records with an invalid JSON field type.
        } on ArgumentError {
          // Ignore records that cannot be converted to the expected map shape.
        }
      }
      final filtered = kind == null
          ? all
          : all.where((entry) => entry.kind == kind).toList(growable: false);
      return filtered.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  static Future<bool> contains(
    ReaderLibraryKind kind,
    int surah,
    int ayah,
  ) async {
    final id = entryId(kind, surah, ayah);
    return (await entries(kind: kind)).any((entry) => entry.id == id);
  }

  static Future<void> save(ReaderLibraryEntry entry) async {
    final preferences = await SharedPreferences.getInstance();
    final current = await entries();
    final next = current.where((item) => item.id != entry.id).toList()
      ..add(entry);
    await preferences.setString(
      _entriesKey,
      jsonEncode(next.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> remove(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final next = (await entries()).where((entry) => entry.id != id);
    await preferences.setString(
      _entriesKey,
      jsonEncode(next.map((item) => item.toJson()).toList()),
    );
  }

  static Future<int> lastPage() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getInt(_lastPageKey) ?? 1).clamp(1, 604);
  }

  static Future<void> saveLastPage(int page) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_lastPageKey, page.clamp(1, 604));
  }
}
