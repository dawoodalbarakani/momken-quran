import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/qvp_data_repository.dart';

void main() {
  group('QvpDataManifest', () {
    final digest = sha256.convert(utf8.encode('qvp-page-bytes')).toString();
    Map<String, Object?> valid() => {
      'name': 'quran-engine-pages-hafs-kfgqpc',
      'version': '0.9.0',
      'format_version': 1,
      'pages': 604,
      'files': {
        '001.qvp': digest,
        '001.words.json': sha256.convert(utf8.encode('{}')).toString(),
        'atlas.qva': sha256.convert(utf8.encode('atlas')).toString(),
      },
    };
    test('accepts the pinned Hafs Madinah release', () {
      final manifest = QvpDataManifest.fromJson(valid());
      expect(manifest.version, '0.9.0');
      expect(manifest.pages, 604);
      expect(manifest.expectedSha256('001.qvp'), digest);
    });
    test('rejects a different release version', () {
      final json = valid()..['version'] = '0.8.0';
      expect(() => QvpDataManifest.fromJson(json), throwsFormatException);
    });
    test('rejects a non-604-page pack', () {
      final json = valid()..['pages'] = 603;
      expect(() => QvpDataManifest.fromJson(json), throwsFormatException);
    });
    test('rejects a modified asset', () {
      final manifest = QvpDataManifest.fromJson(valid());
      expect(() => manifest.verifyAsset('001.qvp', utf8.encode('tampered')), throwsFormatException);
    });
    test('rejects a file not in the release', () {
      final manifest = QvpDataManifest.fromJson(valid());
      expect(() => manifest.expectedSha256('999.qvp'), throwsFormatException);
    });
  });
}
