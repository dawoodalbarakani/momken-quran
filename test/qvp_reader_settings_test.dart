import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/reader_preferences.dart';

void main() {
  group('QvpReaderSettings', () {
    test('enables original surah-name ornaments by default', () {
      expect(const QvpReaderSettings().surahHeaderFrames, isTrue);
      expect(QvpReaderSettings.fromMap({}).surahHeaderFrames, isTrue);
    });

    test('round-trips every persisted QVP setting', () {
      const settings = QvpReaderSettings(
        lineSpacing: 1.3,
        padSide: 24,
        maxAspectSlack: .8,
        fillHeight: false,
        surahHeaderFrames: false,
        panZoomEnabled: false,
        maxZoom: 8,
        hitMaxDistance: 4,
        paperShadow: true,
        zoomMode: 'magnify',
        tajweedEnabled: false,
        pageAppearance: 'paper',
      );
      expect(QvpReaderSettings.fromMap(settings.toMap()).toMap(), settings.toMap());
      expect(QvpReaderSettings.fromMap(settings.toMap()).pageAppearance, 'paper');
    });

    test('clamps numeric settings to supported ranges', () {
      final settings = QvpReaderSettings.fromMap({
        'lineSpacing': 9,
        'padSide': -20,
        'maxAspectSlack': 8,
        'maxZoom': 30,
        'hitMaxDistance': 30,
      });
      expect(settings.lineSpacing, 1.5);
      expect(settings.padSide, 0);
      expect(settings.maxAspectSlack, 1.5);
      expect(settings.maxZoom, 12);
      expect(settings.hitMaxDistance, 12);
    });

    test('keeps zero hit distance as QVP unlimited mode', () {
      final settings = QvpReaderSettings.fromMap({'hitMaxDistance': 0});
      expect(settings.hitMaxDistance, 0);
    });

    test('falls back to automatic page appearance for an unknown mode', () {
      final settings = QvpReaderSettings.fromMap({'pageAppearance': 'sepia'});
      expect(settings.pageAppearance, 'auto');
    });

    test('falls back to stepped zoom for an unknown mode', () {
      final settings = QvpReaderSettings.fromMap({'zoomMode': 'unknown'});
      expect(settings.zoomMode, 'stepped');
    });
  });
}
