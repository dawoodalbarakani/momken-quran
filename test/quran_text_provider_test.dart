import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/quran_text_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('loads the bundled Hafs text without a network request', () async {
    final ayah = await quranAyahText(1, 1);
    expect(ayah, isNotNull);
    expect(ayah, isNotEmpty);
  });

  test('searches the bundled Quran text locally', () async {
    final results = await searchQuranText('الحمد لله رب العالمين');
    expect(results, isNotEmpty);
    expect(results.first['page'], isA<int>());
    expect(results.first['text'], isA<String>());
  });
}
