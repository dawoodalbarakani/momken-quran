import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';
import 'package:momken_quran/data/qvp_data_repository.dart';

void main() {
  group('QvpDataManifest', () {
    final pageBytes = utf8.encode('qvp-page-bytes');
    final pageDigest = sha256.convert(pageBytes).toString();

    Map<String, Object?> validManifest() => {
      'name': 'quran-engine-pages-hafs-kfgqpc',
      'version': '0.9.0',
      'format_version': 1,
      'pages': 604,
      'files': {
        '001.qvp': pageDigest,
        '001.words.json': sha256.convert(utf8.encode('{}')).toString(),
        'atlas.qva': sha256.convert(utf8.encode('atlas')).toString(),
      },
    };

    test('accepts the pinned Hafs Madinah data release', () {
      final manifest = QvpDataManifest.fromJson(validManifest());

      expect(manifest.version, '0.9.0');
      expect(manifest.pages, 604);
      expect(manifest.expectedSha256('001.qvp'), pageDigest);
    });

    test('rejects a different data version', () {
      final json = validManifest()..['version'] = '0.8.0';

      expect(
        () => QvpDataManifest.fromJson(json),
        throwsFormatException,
      );
    });

    test('rejects a pack with an unexpected page count', () {
      final json = validManifest()..['pages'] = 603;

      expect(
        () => QvpDataManifest.fromJson(json),
        throwsFormatException,
      );
    });

    test('rejects a file whose SHA-256 does not match the release metadata', () {
      final manifest = QvpDataManifest.fromJson(validManifest());

      expect(
        () => manifest.verifyAsset('001.qvp', utf8.encode('tampered')),
        throwsFormatException,
      );
    });

    test('rejects a requested file absent from the pinned release', () {
      final manifest = QvpDataManifest.fromJson(validManifest());

      expect(
        () => manifest.expectedSha256('999.qvp'),
        throwsFormatException,
      );
    });
  });
}
