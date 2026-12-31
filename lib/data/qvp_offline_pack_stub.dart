import 'dart:typed_data';

typedef QvpDownloadProgress = void Function(int received, int total);

class QvpOfflinePack {
  static Future<String> ensureReady({QvpDownloadProgress? onProgress}) =>
      Future.error(UnsupportedError('Offline QVP packs require dart:io.'));
  static Future<Uint8List> readAsset(String rootPath, String relative) =>
      Future.error(UnsupportedError('Local QVP files are unavailable on web.'));
}
