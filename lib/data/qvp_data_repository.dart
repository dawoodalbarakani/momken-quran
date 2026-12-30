import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:qvp_flutter/qvp_flutter.dart';

class QvpDataManifest {
  QvpDataManifest._({required this.version, required this.formatVersion, required this.pages, required Map<String, String> files}) : _files = Map.unmodifiable(files);
  static const expectedVersion = '0.9.0';
  static const expectedFormatVersion = 1;
  static const expectedPageCount = 604;
  final String version;
  final int formatVersion;
  final int pages;
  final Map<String, String> _files;
  factory QvpDataManifest.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    final formatVersion = json['format_version'];
    final pages = json['pages'];
    final rawFiles = json['files'];
    if (version != expectedVersion) throw FormatException('Expected QVP data 0.9.0, received $version.');
    if (formatVersion != expectedFormatVersion) throw FormatException('Unsupported QVP page format: $formatVersion.');
    if (pages != expectedPageCount) throw FormatException('Expected 604 Mushaf pages, received $pages.');
    if (rawFiles is! Map) throw const FormatException('QVP VERSION.json has no files map.');
    final files = <String, String>{};
    for (final entry in rawFiles.entries) {
      if (entry.key is! String || entry.value is! String) throw const FormatException('Invalid QVP file digest entry.');
      final path = entry.key as String;
      final digest = entry.value as String;
      if (!RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(digest)) throw FormatException('Invalid SHA-256 digest for $path.');
      files[path] = digest.toLowerCase();
    }
    return QvpDataManifest._(version: version as String, formatVersion: formatVersion as int, pages: pages as int, files: files);
  }
  String expectedSha256(String path) {
    final digest = _files[path];
    if (digest == null) throw FormatException('$path is not listed in QVP data $version.');
    return digest;
  }
  void verifyAsset(String path, List<int> bytes) {
    if (sha256.convert(bytes).toString() != expectedSha256(path)) throw FormatException('Integrity check failed for $path in QVP data $version.');
  }
}

class QvpDataRepository {
  QvpDataRepository({http.Client? client}) : _client = client ?? http.Client(), _ownsClient = client == null;
  static const dataVersion = QvpDataManifest.expectedVersion;
  static const baseUrl = 'https://cdn.quran.ws/qvp/v$dataVersion';
  final http.Client _client;
  final bool _ownsClient;
  final Map<String, Uint8List> _verifiedAssets = {};
  Future<QvpDataManifest>? _manifestFuture;
  Future<QvpDataManifest> loadManifest() => _manifestFuture ??= _fetchManifest().catchError((Object error) { _manifestFuture = null; throw error; });
  Future<QvpDataManifest> _fetchManifest() async {
    final response = await _client.get(Uri.parse('$baseUrl/VERSION.json'));
    if (response.statusCode != 200) throw StateError('Could not load QVP release metadata (HTTP ' + response.statusCode.toString() + ').');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) throw const FormatException('Invalid QVP VERSION.json document.');
    return QvpDataManifest.fromJson(decoded);
  }
  Future<Uint8List> loadVerifiedAsset(String path) async {
    final cached = _verifiedAssets[path];
    if (cached != null) return cached;
    final manifest = await loadManifest();
    manifest.expectedSha256(path);
    final response = await _client.get(Uri.parse('$baseUrl/$path'));
    if (response.statusCode != 200) throw StateError('Could not download $path (HTTP ' + response.statusCode.toString() + ').');
    final bytes = Uint8List.fromList(response.bodyBytes);
    manifest.verifyAsset(path, bytes);
    _verifiedAssets[path] = bytes;
    return bytes;
  }
  Future<QvpAtlas> loadAtlas(QvpEngine engine) async {
    if (engine.formatVersion != QvpDataManifest.expectedFormatVersion) throw FormatException('QVP engine format ' + engine.formatVersion.toString() + ' does not match data format 1.');
    final atlas = engine.loadAtlas(await loadVerifiedAsset('atlas.qva'));
    if (atlas.pages != 604) { atlas.dispose(); throw FormatException('QVP atlas page count mismatch.'); }
    return atlas;
  }
  Future<QvpPage> loadPage(QvpEngine engine, int pageNumber) async {
    if (pageNumber < 1 || pageNumber > 604) throw RangeError.range(pageNumber, 1, 604, 'pageNumber');
    final name = pageNumber.toString().padLeft(3, '0');
    final assets = await Future.wait([loadVerifiedAsset('$name.qvp'), loadVerifiedAsset('$name.words.json')]);
    final page = engine.loadPage(assets[0]);
    try {
      if (page.page != pageNumber) throw FormatException('Requested page $pageNumber but decoded page ' + page.page.toString() + '.');
      page.attachWords(utf8.decode(assets[1]));
      if (!page.hasForm('rasmUthmani')) throw FormatException('Page $pageNumber has no verified Uthmani word form.');
      return page;
    } catch (_) { page.dispose(); rethrow; }
  }
  void dispose() { _verifiedAssets.clear(); if (_ownsClient) _client.close(); }
}