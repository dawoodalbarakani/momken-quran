import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/qvp_data_repository.dart';

void main() {
  const sample = 'verified-qvp-page';
  final sampleBytes = utf8.encode(sample);
  final sampleDigest = sha256.convert(sampleBytes).toString();

  Map<String, Object?> manifestJson({
    String version = 'v1.1.0',
    String mushaf = 'hafs-kfgqpc-1441',
    int formatVersion = 2,
  }) => {
        'version': version,
        'mushaf': mushaf,
        'release': {
          'version': '1.1.0',
          'format_version': formatVersion,
          'pages': 604,
        },
        'files': [
          {
            'name': '001.qvp',
            'bytes': sampleBytes.length,
            'sha256': sampleDigest,
          },
        ],
      };

  test('accepts the pinned QVP format 2 edition manifest', () {
    final manifest = QvpDataManifest.fromJson(manifestJson());
    expect(manifest.version, 'v1.1.0');
    expect(manifest.mushaf, 'hafs-kfgqpc-1441');
    expect(manifest.formatVersion, 2);
    expect(manifest.pages, 604);
    expect(manifest.hasAsset('001.qvp'), isTrue);
    expect(manifest.hasAsset('001.qvl'), isFalse);
    expect(() => manifest.verifyAsset('001.qvp', sampleBytes), returnsNormally);
  });

  test('rejects a legacy page format', () {
    expect(
      () => QvpDataManifest.fromJson(manifestJson(formatVersion: 1)),
      throwsFormatException,
    );
  });

  test('rejects a different Mushaf edition', () {
    expect(
      () => QvpDataManifest.fromJson(
        manifestJson(mushaf: 'hafs-kfgqpc-1405'),
      ),
      throwsFormatException,
    );
  });

  test('rejects altered page bytes before engine decoding', () {
    final manifest = QvpDataManifest.fromJson(manifestJson());
    expect(
      () => manifest.verifyAsset('001.qvp', utf8.encode('tampered')),
      throwsFormatException,
    );
  });

  test('rejects undeclared assets', () {
    final manifest = QvpDataManifest.fromJson(manifestJson());
    expect(
      () => manifest.verifyAsset('002.qvp', sampleBytes),
      throwsFormatException,
    );
  });
}
