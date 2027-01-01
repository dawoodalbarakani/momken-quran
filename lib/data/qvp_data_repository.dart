import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:qvp_flutter/qvp_flutter.dart';

import 'qvp_offline_pack_stub.dart'
    if (dart.library.io) 'qvp_offline_pack_io.dart' as offline;

class QvpDataManifest {
  QvpDataManifest._({
    required this.version,
    required this.mushaf,
    required this.formatVersion,
    required this.pages,
    required Map<String, String> files,
    required Map<String, int> sizes,
  })  : _files = Map.unmodifiable(files),
        _sizes = Map.unmodifiable(sizes);

  static const expectedVersion = 'v1.1.0';
  static const expectedMushaf = 'hafs-kfgqpc-1441';
  static const expectedFormatVersion = 2;
  static const expectedPageCount = 604;

  final String version;
  final String mushaf;
  final int formatVersion;
  final int pages;
  final Map<String, String> _files;
  final Map<String, int> _sizes;

  factory QvpDataManifest.fromVersionJson(Map<String, Object?> json) {
    final filesJson = json['files'];
    if (json['version'] != '1.1.0' ||
        json['mushaf'] != expectedMushaf ||
        json['format_version'] != expectedFormatVersion ||
        json['pages'] != expectedPageCount ||
        filesJson is! Map) {
      throw const FormatException(
        'Offline VERSION.json does not match the pinned Mushaf.',
      );
    }

    final files = <String, String>{};
    for (final entry in filesJson.entries) {
      final name = entry.key;
      final digest = entry.value;
      if (name is! String ||
          name.isEmpty ||
          name.startsWith('/') ||
          name.contains(String.fromCharCode(92)) ||
          name.split('/').any((part) => part == '..' || part.isEmpty) ||
          digest is! String ||
          !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(digest)) {
        throw FormatException('Invalid offline asset integrity entry: $name.');
      }
      files[name] = digest.toLowerCase();
    }

    return QvpDataManifest._(
      version: expectedVersion,
      mushaf: expectedMushaf,
      formatVersion: expectedFormatVersion,
      pages: expectedPageCount,
      files: files,
      sizes: const {},
    );
  }

  factory QvpDataManifest.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    final mushaf = json['mushaf'];
    final release = json['release'];
    final rawFiles = json['files'];

    if (version != expectedVersion) {
      throw FormatException(
        'Expected QVP data $expectedVersion, received $version.',
      );
    }
    if (mushaf != expectedMushaf) {
      throw FormatException('Expected $expectedMushaf, received $mushaf.');
    }
    if (release is! Map) {
      throw const FormatException('QVP manifest has no release metadata.');
    }

    final releaseVersion =
        release['version']?.toString().replaceFirst(RegExp(r'^v'), '');
    final formatVersion = release['format_version'];
    final pages = release['pages'] ?? release['page_count'];
    if (releaseVersion != '1.1.0') {
      throw FormatException(
        'Unexpected QVP release metadata version: $releaseVersion.',
      );
    }
    if (formatVersion != expectedFormatVersion) {
      throw FormatException('Unsupported QVP page format: $formatVersion.');
    }
    if (pages != expectedPageCount) {
      throw FormatException('Expected 604 Mushaf pages, received $pages.');
    }
    if (rawFiles is! List) {
      throw const FormatException('QVP manifest files must be an array.');
    }

    final files = <String, String>{};
    final sizes = <String, int>{};
    for (final item in rawFiles) {
      if (item is! Map) {
        throw const FormatException('Invalid QVP manifest file entry.');
      }
      final name = item['name'];
      final digest = item['sha256'];
      final bytes = item['bytes'];
      if (name is! String ||
          name.isEmpty ||
          name.startsWith('/') ||
          name.contains(String.fromCharCode(92)) ||
          name.split('/').any((part) => part == '..' || part.isEmpty)) {
        throw const FormatException('Invalid QVP manifest file name.');
      }
      if (digest is! String ||
          !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(digest)) {
        throw FormatException('Invalid SHA-256 digest for $name.');
      }
      if (bytes is! int || bytes < 0) {
        throw FormatException('Invalid byte length for $name.');
      }
      if (files.containsKey(name)) {
        throw FormatException('Duplicate QVP manifest entry: $name.');
      }
      files[name] = digest.toLowerCase();
      sizes[name] = bytes;
    }

    return QvpDataManifest._(
      version: version as String,
      mushaf: mushaf as String,
      formatVersion: formatVersion as int,
      pages: pages as int,
      files: files,
      sizes: sizes,
    );
  }

  bool hasAsset(String path) => _files.containsKey(path);

  bool get hasCompleteLetterLayers => List.generate(
        expectedPageCount,
        (index) => (index + 1).toString().padLeft(3, '0'),
      ).every((page) => hasAsset('$page.qvl'));

  bool get hasOrnaments => hasAsset('ornaments.qvo');

  String get openingFramePath => 'opening/opening-$expectedMushaf.qvo';

  bool get hasOpeningFrames => hasAsset(openingFramePath);

  String expectedSha256(String path) {
    final digest = _files[path];
    if (digest == null) {
      throw FormatException('$path is not listed in QVP data $version.');
    }
    return digest;
  }

  void verifyAsset(String path, List<int> bytes) {
    final expectedSize = _sizes[path];
    if (expectedSize != null && bytes.length != expectedSize) {
      throw FormatException(
        'Byte length mismatch for $path in QVP data $version.',
      );
    }
    if (sha256.convert(bytes).toString() != expectedSha256(path)) {
      throw FormatException(
        'SHA-256 integrity check failed for $path in QVP data $version.',
      );
    }
  }
}

class QvpDataRepository {
  QvpDataRepository({http.Client? client, this.onDownloadProgress})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const dataVersion = QvpDataManifest.expectedVersion;
  static const mushaf = QvpDataManifest.expectedMushaf;
  static const tajweedVersion = 'v0.6.0';
  static const tajweedScheme = 'dar-al-maarifa';
  static const baseUrl = 'https://cdn.quran.ws/qvp/$dataVersion/$mushaf';
  static const tajweedUrl =
      'https://cdn.quran.ws/tajweed/$tajweedVersion/$mushaf/$tajweedScheme.qtd';

  final http.Client _client;
  final bool _ownsClient;
  final offline.QvpDownloadProgress? onDownloadProgress;
  final Map<String, Uint8List> _verifiedAssets = {};
  Future<QvpDataManifest>? _manifestFuture;
  String? _localRootPath;

  Future<QvpDataManifest> loadManifest() =>
      _manifestFuture ??= _fetchManifest().catchError((Object error) {
        _manifestFuture = null;
        throw error;
      });

  Future<QvpDataManifest> _fetchManifest() async {
    if (!kIsWeb) {
      _localRootPath = await offline.QvpOfflinePack.ensureReady(
        onProgress: onDownloadProgress,
      );
      final bytes = await offline.QvpOfflinePack.readAsset(
        _localRootPath!,
        'VERSION.json',
      );
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Invalid offline QVP VERSION.json.');
      }
      final manifest = QvpDataManifest.fromVersionJson(decoded);
      if (!manifest.hasCompleteLetterLayers ||
          !manifest.hasOrnaments ||
          !manifest.hasOpeningFrames) {
        throw const FormatException(
          'Pinned QVP archive must contain all 604 QVL layers, the licensed QVO set and Hafs 1441 opening frames.',
        );
      }
      return manifest;
    }

    final response = await _client.get(Uri.parse('$baseUrl/manifest.json'));
    if (response.statusCode != 200) {
      throw StateError(
        'Could not load QVP manifest (HTTP ${response.statusCode}).',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid QVP manifest document.');
    }
    return QvpDataManifest.fromJson(decoded);
  }

  Future<Uint8List> loadVerifiedAsset(String path) async {
    final cached = _verifiedAssets[path];
    if (cached != null) return cached;

    final manifest = await loadManifest();
    manifest.expectedSha256(path);
    if (!kIsWeb) {
      final root = _localRootPath;
      if (root == null) {
        throw StateError('Offline Quran data directory is not initialized.');
      }
      final bytes = await offline.QvpOfflinePack.readAsset(root, path);
      manifest.verifyAsset(path, bytes);
      _verifiedAssets[path] = bytes;
      return bytes;
    }

    final response = await _client.get(Uri.parse('$baseUrl/$path'));
    if (response.statusCode != 200) {
      throw StateError(
        'Could not download $path (HTTP ${response.statusCode}).',
      );
    }
    final bytes = Uint8List.fromList(response.bodyBytes);
    manifest.verifyAsset(path, bytes);
    _verifiedAssets[path] = bytes;
    return bytes;
  }

  Future<QvpOrnaments?> loadOrnaments(QvpEngine engine) async {
    final manifest = await loadManifest();
    if (!manifest.hasOrnaments) return null;

    final set = engine.loadOrnaments(await loadVerifiedAsset('ornaments.qvo'));
    try {
      QvpOrnamentStyle? selectedStyle;
      for (final style in set.styles()) {
        if (style.style == mushaf) {
          selectedStyle = style;
          break;
        }
      }
      if (selectedStyle == null || !selectedStyle.isComplete) {
        throw FormatException('QVO set has no complete $mushaf ornament style.');
      }
      final selectedOrnaments =
          set.list.where((ornament) => ornament.style == mushaf).toList();
      if (selectedOrnaments.isEmpty ||
          selectedOrnaments.any((ornament) =>
              ornament.licence.status != 'confirmed' ||
              !ornament.licence.redistributable)) {
        throw const FormatException(
          'QVO ornaments do not all have confirmed redistributable licences.',
        );
      }
      if (!manifest.hasOpeningFrames) {
        throw const FormatException(
          'QVO set is missing the Hafs 1441 opening-page frames.',
        );
      }
      final previousCount = set.count;
      set.add(await loadVerifiedAsset(manifest.openingFramePath));
      if (set.count <= previousCount) {
        throw FormatException(
          'QVO opening frame ${manifest.openingFramePath} was not added to the ornament set.',
        );
      }
      return set;
    } catch (_) {
      set.dispose();
      rethrow;
    }
  }

  Future<QvpAtlas> loadAtlas(QvpEngine engine) async {
    final manifest = await loadManifest();
    if (engine.formatVersion != manifest.formatVersion) {
      throw FormatException(
        'QVP engine format ${engine.formatVersion} does not match data format ${manifest.formatVersion}.',
      );
    }
    final atlas = engine.loadAtlas(await loadVerifiedAsset('atlas.qva'));
    if (atlas.pages != QvpDataManifest.expectedPageCount) {
      atlas.dispose();
      throw const FormatException('QVP atlas page count mismatch.');
    }
    return atlas;
  }

  Future<QvpPage> loadPage(QvpEngine engine, int pageNumber) async {
    if (pageNumber < 1 || pageNumber > QvpDataManifest.expectedPageCount) {
      throw RangeError.range(pageNumber, 1, 604, 'pageNumber');
    }
    final name = pageNumber.toString().padLeft(3, '0');
    final bytes = await loadVerifiedAsset('$name.qvp');
    final page = engine.loadPage(bytes);
    if (page.page != pageNumber) {
      page.dispose();
      throw FormatException(
        'Requested page $pageNumber but decoded page ${page.page}.',
      );
    }
    return page;
  }

  Future<bool> attachLetters(QvpPage page, int pageNumber) async {
    final name = pageNumber.toString().padLeft(3, '0');
    final assetPath = '$name.qvl';
    final manifest = await loadManifest();
    if (!manifest.hasAsset(assetPath)) return false;
    final bytes = await loadVerifiedAsset(assetPath);
    if (!page.attachLetters(bytes)) {
      throw FormatException(
        'QVP engine refused the verified letter layer $name.qvl.',
      );
    }
    return page.hasLetters();
  }

  Future<QvpTajweed> loadTajweed(QvpEngine engine) async {
    late final Uint8List bytes;
    if (kIsWeb) {
      final manifestResponse = await _client.get(
        Uri.parse('https://cdn.quran.ws/tajweed/$tajweedVersion/manifest.json'),
      );
      if (manifestResponse.statusCode != 200) {
        throw StateError(
          'Could not load Tajweed manifest (HTTP ${manifestResponse.statusCode}).',
        );
      }
      final decoded = jsonDecode(utf8.decode(manifestResponse.bodyBytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['version'] != tajweedVersion) {
        throw const FormatException('Invalid pinned Tajweed manifest.');
      }
      final editions = decoded['editions'];
      final editionFiles = editions is Map ? editions[mushaf] : null;
      if (editionFiles is! List) {
        throw FormatException('Tajweed release has no $mushaf edition.');
      }
      final assetPath = '$mushaf/$tajweedScheme.qtd';
      Map? entry;
      for (final candidate in editionFiles) {
        if (candidate is Map && candidate['name'] == assetPath) {
          entry = candidate;
          break;
        }
      }
      if (entry == null) {
        throw FormatException('Tajweed manifest does not declare $assetPath.');
      }
      final expectedBytes = entry['bytes'];
      final expectedDigest = entry['sha256'];
      if (expectedBytes is! int ||
          expectedDigest is! String ||
          !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(expectedDigest)) {
        throw const FormatException(
          'Invalid Tajweed asset integrity metadata.',
        );
      }
      final response = await _client.get(Uri.parse(tajweedUrl));
      if (response.statusCode != 200) {
        throw StateError(
          'Could not download Tajweed scheme (HTTP ${response.statusCode}).',
        );
      }
      bytes = Uint8List.fromList(response.bodyBytes);
      if (bytes.length != expectedBytes ||
          sha256.convert(bytes).toString() != expectedDigest.toLowerCase()) {
        throw const FormatException('Tajweed scheme integrity check failed.');
      }
    } else {
      final data = await rootBundle.load(
        'assets/qvp/tajweed/dar-al-maarifa.qtd',
      );
      bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final expectedDigest = (await rootBundle.loadString(
        'assets/qvp/tajweed/dar-al-maarifa.qtd.sha256',
      )).trim().split(RegExp(r'\s+')).first.toLowerCase();
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(expectedDigest) ||
          sha256.convert(bytes).toString() != expectedDigest) {
        throw const FormatException(
          'Bundled Tajweed scheme integrity check failed.',
        );
      }
    }

    final scheme = engine.loadTajweed(bytes);
    final edition = scheme.header['edition'];
    final editionId = edition is Map ? edition['id'] : null;
    if (scheme.scheme != tajweedScheme || editionId != mushaf) {
      scheme.dispose();
      throw const FormatException(
        'Tajweed scheme does not match the pinned Mushaf edition.',
      );
    }
    return scheme;
  }

  void dispose() {
    _verifiedAssets.clear();
    if (_ownsClient) _client.close();
  }
}
