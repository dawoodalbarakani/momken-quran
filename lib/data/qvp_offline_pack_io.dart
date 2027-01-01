import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

typedef QvpDownloadProgress = void Function(int received, int total);

class QvpOfflinePack {
  QvpOfflinePack._();

  static const dataVersion = '1.1.0';
  static const mushaf = 'hafs-kfgqpc-1441';
  static const archiveName = 'quran-engine-pages-hafs-kfgqpc-1441.tar.gz';
  static const archiveUrl =
      'https://github.com/quran-ws/quran-engine/releases/download/data-v1.1.0/$archiveName';
  static const archiveBytes = 54040091;
  static const archiveSha256 =
      'dd3a2aabd2b5396257ae7bc8992a5d1db02ffebd83c7a862b6adfe940c4556e3';
  static const packDirectoryName = 'quran-engine-pages-hafs-kfgqpc-1441';

  static Future<String>? _installing;

  static Future<String> ensureReady({
    QvpDownloadProgress? onProgress,
  }) =>
      _installing ??= _ensureReady(onProgress: onProgress).whenComplete(() {
        _installing = null;
      });

  static Future<String> _ensureReady({
    QvpDownloadProgress? onProgress,
  }) async {
    final support = await getApplicationSupportDirectory();
    final parent = Directory(
      '${support.path}${Platform.pathSeparator}qvp${Platform.pathSeparator}v$dataVersion',
    );
    final active = Directory(
      '${parent.path}${Platform.pathSeparator}$mushaf',
    );
    final backup = Directory('${active.path}.previous');

    await parent.create(recursive: true);
    await _removeStaleStaging(parent);
    if (await _isComplete(active)) {
      if (await backup.exists()) await backup.delete(recursive: true);
      return active.path;
    }
    if (await _isComplete(backup)) {
      if (await active.exists()) await active.delete(recursive: true);
      await backup.rename(active.path);
      return active.path;
    }

    final staging = Directory(
      '${parent.path}${Platform.pathSeparator}.staging-${DateTime.now().microsecondsSinceEpoch}',
    );
    await staging.create(recursive: true);
    final archiveFile = File(
      '${staging.path}${Platform.pathSeparator}$archiveName',
    );
    try {
      await _downloadArchive(archiveFile, onProgress);
      final archiveDigest = await sha256.bind(archiveFile.openRead()).first;
      if (archiveFile.lengthSync() != archiveBytes ||
          archiveDigest.toString() != archiveSha256) {
        throw const FormatException(
          'Quran.ws page archive failed its pinned SHA-256 or size check.',
        );
      }

      await extractFileToDisk(archiveFile.path, staging.path);
      final extracted = Directory(
        '${staging.path}${Platform.pathSeparator}$packDirectoryName',
      );
      await _verifyExtractedPack(extracted);

      if (await backup.exists()) await backup.delete(recursive: true);
      if (await active.exists()) await active.rename(backup.path);
      try {
        await extracted.rename(active.path);
        await File(
          '${active.path}${Platform.pathSeparator}.momken-installed.json',
        ).writeAsString(jsonEncode({
          'version': dataVersion,
          'mushaf': mushaf,
          'archive_sha256': archiveSha256,
        }));
        if (await backup.exists()) await backup.delete(recursive: true);
      } catch (_) {
        if (await active.exists()) await active.delete(recursive: true);
        if (await backup.exists()) await backup.rename(active.path);
        rethrow;
      }
      return active.path;
    } finally {
      if (await staging.exists()) await staging.delete(recursive: true);
    }
  }

  static Future<void> _downloadArchive(
    File destination,
    QvpDownloadProgress? onProgress,
  ) async {
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(archiveUrl));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw HttpException(
          'Could not download Quran.ws page archive (HTTP ${response.statusCode}).',
        );
      }
      final responseLength = response.contentLength ?? 0;
      final total = responseLength > 0 ? responseLength : archiveBytes;
      final output = destination.openWrite();
      var received = 0;
      var lastReported = 0;
      try {
        await for (final chunk in response.stream) {
          received += chunk.length;
          output.add(chunk);
          if (received - lastReported >= 512 * 1024) {
            lastReported = received;
            onProgress?.call(received, total);
          }
        }
        await output.flush();
      } finally {
        await output.close();
      }
      if (received != archiveBytes) {
        throw FormatException(
          'Incomplete Quran.ws archive: expected $archiveBytes bytes, received $received.',
        );
      }
      onProgress?.call(received, total);
    } finally {
      client.close();
    }
  }

  static Future<void> _verifyExtractedPack(Directory root) async {
    if (!await root.exists()) {
      throw const FormatException('The Quran.ws archive has an unexpected root folder.');
    }
    final versionFile = File(
      '${root.path}${Platform.pathSeparator}VERSION.json',
    );
    if (!await versionFile.exists()) {
      throw const FormatException('Quran.ws archive has no VERSION.json.');
    }
    final decoded = jsonDecode(await versionFile.readAsString());
    if (decoded is! Map<String, dynamic> ||
        decoded['version'] != dataVersion ||
        decoded['mushaf'] != mushaf ||
        decoded['format_version'] != 2 ||
        decoded['pages'] != 604) {
      throw const FormatException(
        'Quran.ws archive metadata does not match the pinned Mushaf release.',
      );
    }
    final files = decoded['files'];
    if (files is! Map<String, dynamic> || files.isEmpty) {
      throw const FormatException('Quran.ws VERSION.json has no file digests.');
    }
    final letters = decoded['letters'];
    final ornaments = decoded['ornaments'];
    if (letters is! Map || letters['count'] != 604) {
      throw const FormatException(
        'Pinned Quran.ws archive must contain all 604 matching QVL letter layers.',
      );
    }
    if (ornaments is! Map || ornaments['redistributable_only'] != true) {
      throw const FormatException(
        'Pinned Quran.ws archive must declare its confirmed redistributable ornament set.',
      );
    }
    for (var page = 1; page <= 604; page++) {
      final name = '${page.toString().padLeft(3, '0')}.qvl';
      if (!files.containsKey(name)) {
        throw FormatException('Quran.ws archive is missing letter layer $name.');
      }
    }
    for (final requiredAsset in [
      'ornaments.qvo',
      'opening/opening-hafs-kfgqpc-1441.qvo',
    ]) {
      if (!files.containsKey(requiredAsset)) {
        throw FormatException('Quran.ws archive is missing $requiredAsset.');
      }
    }

    for (final entry in files.entries) {
      final relative = entry.key;
      final expectedDigest = entry.value;
      if (relative.isEmpty ||
          relative.startsWith('/') ||
          relative.contains(r'\') ||
          relative.split('/').any((part) => part == '..' || part.isEmpty) ||
          expectedDigest is! String ||
          !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(expectedDigest)) {
        throw FormatException('Invalid file integrity entry: $relative.');
      }
      final file = File(
        '${root.path}${Platform.pathSeparator}${relative.replaceAll('/', Platform.pathSeparator)}',
      );
      if (!await file.exists()) {
        throw FormatException('Quran.ws archive is missing $relative.');
      }
      final actual = await sha256.bind(file.openRead()).first;
      if (actual.toString() != expectedDigest.toLowerCase()) {
        throw FormatException('SHA-256 integrity check failed for $relative.');
      }
    }

    final pageFiles = root
        .listSync(followLinks: false)
        .whereType<File>()
        .where((file) => file.path.endsWith('.qvp'))
        .length;
    if (pageFiles != 604) {
      throw FormatException('Expected 604 QVP pages, found $pageFiles.');
    }
    final atlas = File('${root.path}${Platform.pathSeparator}atlas.qva');
    if (!await atlas.exists()) {
      throw const FormatException('Quran.ws archive is missing atlas.qva.');
    }
  }

  static Future<void> _removeStaleStaging(Directory parent) async {
    await for (final entity in parent.list(followLinks: false)) {
      final name = entity.path.split(Platform.pathSeparator).last;
      if (entity is Directory && name.startsWith('.staging-')) {
        await entity.delete(recursive: true);
      }
    }
  }

  static Future<bool> _isComplete(Directory root) async {
    try {
      final marker = File(
        '${root.path}${Platform.pathSeparator}.momken-installed.json',
      );
      if (!await marker.exists()) return false;
      final decoded = jsonDecode(await marker.readAsString());
      if (decoded is! Map<String, dynamic> ||
          decoded['version'] != dataVersion ||
          decoded['mushaf'] != mushaf ||
          decoded['archive_sha256'] != archiveSha256) {
        return false;
      }
      for (final name in ['VERSION.json', 'atlas.qva', '001.qvp', '604.qvp']) {
        if (!await File('${root.path}${Platform.pathSeparator}$name').exists()) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<Uint8List> readAsset(String rootPath, String relative) async {
    if (relative.isEmpty ||
        relative.startsWith('/') ||
        relative.contains(r'\') ||
        relative.split('/').any((part) => part == '..' || part.isEmpty)) {
      throw ArgumentError.value(relative, 'relative', 'Invalid QVP asset path.');
    }
    final file = File(
      '$rootPath${Platform.pathSeparator}${relative.replaceAll('/', Platform.pathSeparator)}',
    );
    return file.readAsBytes();
  }
}
