import 'package:flutter/services.dart' show rootBundle;
import 'package:quran_text/quran_text.dart';

Mushaf? _mushaf;
Future<Mushaf>? _loading;

Future<Mushaf> _load() => _mushaf != null
    ? Future.value(_mushaf)
    : _loading ??= Mushaf.hafs(read: rootBundle.loadString).then((value) {
        _mushaf = value;
        _loading = null;
        return value;
      }).catchError((Object error) {
        _loading = null;
        throw error;
      });

Future<String?> quranAyahText(int surah, int ayah) async {
  final mushaf = await _load();
  return mushaf.ayah(surah, ayah).text;
}

Future<List<Map<String, Object?>>> searchQuranText(String query) async {
  final mushaf = await _load();
  return mushaf.search(query).take(50).map((span) => {
        'text': span.text,
        'ayah': span.firstAyah?.key,
        'page': span.page.number,
      }).toList(growable: false);
}

Future<int?> quranSurahFirstPage(int surah) async {
  final mushaf = await _load();
  return mushaf.ayah(surah, 1).page.number;
}
