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

  test('accepts the offline VERSION.json digest map', () {
    final manifest = QvpDataManifest.fromVersionJson({
      'version': '1.1.0',
      'mushaf': 'hafs-kfgqpc-1441',
      'format_version': 2,
      'pages': 604,
      'files': {
        '001.qvp': sampleDigest,
        '001.qvl': sampleDigest,
        'ornaments.qvo': sampleDigest,
        'opening/opening-hafs-kfgqpc-1441.qvo': sampleDigest,
      },
    });
    expect(manifest.version, 'v1.1.0');
    expect(manifest.hasAsset('001.qvp'), isTrue);
    expect(manifest.hasAsset('001.qvl'), isTrue);
    expect(manifest.hasOrnaments, isTrue);
    expect(manifest.hasOpeningFrames, isTrue);
    expect(() => manifest.verifyAsset('001.qvp', sampleBytes), returnsNormally);
  });

  test('rejects offline path traversal and a wrong edition', () {
    final invalidPath = {
      'version': '1.1.0',
      'mushaf': 'hafs-kfgqpc-1441',
      'format_version': 2,
      'pages': 604,
      'files': {'../outside.qvp': sampleDigest},
    };
    expect(
      () => QvpDataManifest.fromVersionJson(invalidPath),
      throwsFormatException,
    );
    final invalidEdition = {
      ...invalidPath,
      'mushaf': 'hafs-kfgqpc-1405',
      'files': {'001.qvp': sampleDigest},
    };
    expect(
      () => QvpDataManifest.fromVersionJson(invalidEdition),
      throwsFormatException,
    );
  });

  test('recognizes the complete native QVL and QVO asset set', () {
    final files = <String, String>{
      for (var page = 1; page <= 604; page++)
        '${page.toString().padLeft(3, '0')}.qvl': sampleDigest,
      'ornaments.qvo': sampleDigest,
      'opening/opening-hafs-kfgqpc-1441.qvo': sampleDigest,
    };
    final manifest = QvpDataManifest.fromVersionJson({
      'version': '1.1.0',
      'mushaf': 'hafs-kfgqpc-1441',
      'format_version': 2,
      'pages': 604,
      'files': files,
    });
    expect(manifest.hasCompleteLetterLayers, isTrue);
    expect(manifest.hasOrnaments, isTrue);
    expect(manifest.hasOpeningFrames, isTrue);
  });

  test('does not claim complete letter support when a single QVL is absent', () {
    final files = <String, String>{
      for (var page = 1; page <= 604; page++)
        if (page != 42) '${page.toString().padLeft(3, '0')}.qvl': sampleDigest,
    };
    final manifest = QvpDataManifest.fromVersionJson({
      'version': '1.1.0',
      'mushaf': 'hafs-kfgqpc-1441',
      'format_version': 2,
      'pages': 604,
      'files': files,
    });
    expect(manifest.hasCompleteLetterLayers, isFalse);
  });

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
