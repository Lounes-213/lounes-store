import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../features/store/domain/store_app.dart';
import '../utils/web_download.dart';

class AndroidInstallerService {
  const AndroidInstallerService();

  static const MethodChannel _method =
      MethodChannel('com.lounes.store/installer');
  static const EventChannel _events = EventChannel('com.lounes.store/progress');

  bool get isAndroidNative =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Stream<(String appId, DownloadTaskState state)> get progressStream {
    if (!isAndroidNative) return const Stream.empty();
    return _events.receiveBroadcastStream().map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      final appId = (map['appId'] ?? '').toString();
      final state = DownloadTaskState(
        progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
        downloadedBytes: (map['downloaded'] as num?)?.toInt() ?? 0,
        totalBytes: (map['total'] as num?)?.toInt() ?? 0,
        status: (map['status'] ?? 'downloading').toString(),
      );
      return (appId, state);
    });
  }

  Future<Map<String, String?>> getInstalledVersionsBatch(
    List<String> packageNames,
  ) async {
    if (!isAndroidNative || packageNames.isEmpty) return const {};
    try {
      final res = await _method.invokeMapMethod<String, String?>(
        'getInstalledVersionsBatch',
        {'packageNames': packageNames},
      );
      return res ?? const {};
    } catch (_) {
      return const {};
    }
  }

  Future<bool> canInstallPackages() async {
    if (!isAndroidNative) return true;
    try {
      return await _method.invokeMethod<bool>('canInstallPackages') ?? false;
    } catch (_) {
      return true;
    }
  }

  Future<void> openInstallPermissionSettings() async {
    if (!isAndroidNative) return;
    try {
      await _method.invokeMethod<void>('openInstallPermissionSettings');
    } catch (_) {}
  }

  Future<bool> isApkDownloaded(String fileName) async {
    if (!isAndroidNative || fileName.isEmpty) return false;
    try {
      return await _method.invokeMethod<bool>('isApkDownloaded', {
            'fileName': fileName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> downloadOnly({
    required String appId,
    required String url,
    required String fileName,
  }) async {
    if (!isAndroidNative) {
      return openExternalUrl(url);
    }
    try {
      return await _method.invokeMethod<bool>('downloadOnly', {
            'appId': appId,
            'url': url,
            'fileName': fileName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> installCachedApk(String fileName) async {
    if (!isAndroidNative || fileName.isEmpty) return false;
    try {
      return await _method.invokeMethod<bool>('installCachedApk', {
            'fileName': fileName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> downloadAndInstall({
    required String appId,
    required String url,
    required String fileName,
  }) async {
    if (!isAndroidNative) {
      return openExternalUrl(url);
    }
    try {
      return await _method.invokeMethod<bool>('downloadAndInstall', {
            'appId': appId,
            'url': url,
            'fileName': fileName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openApp(String packageName) async {
    if (!isAndroidNative || packageName.isEmpty) return false;
    try {
      return await _method.invokeMethod<bool>('openApp', {
            'packageName': packageName,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openExternalUrl(String url) async {
    if (kIsWeb) {
      return openUrlOnWeb(url);
    }
    if (!isAndroidNative) return false;
    try {
      return await _method.invokeMethod<bool>('openExternalUrl', {
            'url': url,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<int> getApkCacheSize() async {
    if (!isAndroidNative) return 0;
    try {
      return await _method.invokeMethod<int>('getApkCacheSize') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<int> clearApkCache() async {
    if (!isAndroidNative) return 0;
    try {
      return await _method.invokeMethod<int>('clearApkCache') ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
