import 'quran_text_provider_stub.dart'
    if (dart.library.io) 'quran_text_provider_io.dart' as implementation;

Future<String?> quranAyahText(int surah, int ayah) =>
    implementation.quranAyahText(surah, ayah);

Future<List<Map<String, Object?>>> searchQuranText(String query) =>
    implementation.searchQuranText(query);

Future<int?> quranSurahFirstPage(int surah) =>
    implementation.quranSurahFirstPage(surah);
