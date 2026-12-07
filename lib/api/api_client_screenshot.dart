part of 'api_client.dart';

/// One screenshot file produced by the OAS side.
class ScriptScreenshotItem {
  /// Creates one screenshot item.
  const ScriptScreenshotItem({
    required this.name,
    required this.size,
    required this.createdAt,
  });

  /// File name: `YYYYmmdd_HHMMSS_fff_<script>.png`
  /// (legacy `<script>_YYYYmmdd_HHMMSS_fff.png` files are still accepted).
  final String name;

  /// File size in bytes.
  final int size;

  /// Creation time as unix seconds decoded from the file name.
  final double createdAt;

  /// Parses one backend item payload.
  factory ScriptScreenshotItem.fromJson(Map<String, dynamic> json) {
    return ScriptScreenshotItem(
      name: (json['name'] ?? '').toString(),
      size: (json['size'] as num?)?.toInt() ?? 0,
      createdAt: (json['created_at'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Result of one capture request.
class ScriptScreenshotCapture {
  /// Creates one capture result.
  const ScriptScreenshotCapture({
    required this.name,
    required this.path,
    required this.absPath,
    required this.size,
    required this.width,
    required this.height,
    required this.elapsedMs,
  });

  /// File name.
  final String name;

  /// Path relative to the OAS root, e.g. `log/screenshot/20261202_111653_111_oas4.png`.
  final String path;

  /// Absolute path on the OAS machine (empty when unknown).
  final String absPath;

  /// File size in bytes.
  final int size;

  /// Image width in pixels.
  final int width;

  /// Image height in pixels.
  final int height;

  /// Server-side elapsed time in milliseconds.
  final int elapsedMs;

  /// Parses one backend capture payload.
  factory ScriptScreenshotCapture.fromJson(Map<String, dynamic> json) {
    return ScriptScreenshotCapture(
      name: (json['name'] ?? '').toString(),
      path: (json['path'] ?? '').toString(),
      absPath: (json['abs_path'] ?? '').toString(),
      size: (json['size'] as num?)?.toInt() ?? 0,
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      elapsedMs: (json['elapsed_ms'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Result of one cleanup request.
class ScriptScreenshotCleanup {
  /// Creates one cleanup result.
  const ScriptScreenshotCleanup({
    required this.olderThanDays,
    required this.removed,
    required this.failed,
    required this.freedBytes,
  });

  /// Retention window used by this cleanup.
  final int olderThanDays;

  /// Number of deleted files.
  final int removed;

  /// Number of files that failed to delete.
  final int failed;

  /// Freed bytes.
  final int freedBytes;

  /// Parses one backend cleanup payload.
  factory ScriptScreenshotCleanup.fromJson(Map<String, dynamic> json) {
    return ScriptScreenshotCleanup(
      olderThanDays: (json['older_than_days'] as num?)?.toInt() ?? 0,
      removed: (json['removed'] as num?)?.toInt() ?? 0,
      failed: (json['failed'] as num?)?.toInt() ?? 0,
      freedBytes: (json['freed_bytes'] as num?)?.toInt() ?? 0,
    );
  }
}

extension ApiClientScreenshotX on ApiClient {
  /// Lists screenshots of one script instance (newest first).
  Future<List<ScriptScreenshotItem>> getScriptScreenshots(
    String scriptName, {
    int limit = 200,
  }) async {
    final res = await request(
      () => get(
        '/script/${Uri.encodeComponent(scriptName)}/screenshots',
        queryParameters: {'limit': limit},
        options: _screenshotNoCacheOptions(),
      ),
    );
    if (!res.isSuccess) {
      return const [];
    }
    final data = res.data;
    if (data is! Map) {
      return const [];
    }
    final rawItems = data['items'];
    if (rawItems is! List) {
      return const [];
    }
    return rawItems
        .whereType<Map>()
        .map((item) => ScriptScreenshotItem.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .where((item) => item.name.isNotEmpty)
        .toList();
  }

  /// Requests one native-resolution screenshot of the given script instance.
  Future<ScriptScreenshotCapture?> captureScriptScreenshot(
    String scriptName,
  ) async {
    final res = await request(
      () => post(
        '/script/${Uri.encodeComponent(scriptName)}/screenshot',
        options: _screenshotNoCacheOptions(),
      ),
    );
    if (!res.isSuccess || res.data is! Map) {
      return null;
    }
    return ScriptScreenshotCapture.fromJson(
      Map<String, dynamic>.from(res.data as Map),
    );
  }

  /// Deletes screenshots older than [olderThanDays] (by file name date).
  Future<ScriptScreenshotCleanup?> cleanupScriptScreenshots(
    String scriptName, {
    int olderThanDays = 30,
  }) async {
    final res = await request(
      () => delete(
        '/script/${Uri.encodeComponent(scriptName)}/screenshots',
        queryParameters: {'older_than_days': olderThanDays},
        options: _screenshotNoCacheOptions(),
      ),
    );
    if (!res.isSuccess || res.data is! Map) {
      return null;
    }
    return ScriptScreenshotCleanup.fromJson(
      Map<String, dynamic>.from(res.data as Map),
    );
  }

  /// Resolves the absolute URI of one screenshot for display widgets.
  String buildScriptScreenshotUrl(String scriptName, String fileName) {
    final base = _screenshotBaseUri();
    return base
        .replace(
          pathSegments: [
            ...base.pathSegments.where((segment) => segment.isNotEmpty),
            'script',
            scriptName,
            'screenshots',
            fileName,
          ],
        )
        .toString();
  }

  Options _screenshotNoCacheOptions() {
    final cacheOptions = _cacheOptions.copyWith(policy: CachePolicy.noCache);
    return Options(
      extra: cacheOptions.toExtra(),
      headers: const {'Cache-Control': 'no-cache', 'Pragma': 'no-cache'},
    );
  }

  Uri _screenshotBaseUri() {
    final normalized = address.trim().isEmpty
        ? ApiClient._defaultAddress
        : address.trim();
    return Uri.parse(normalized);
  }
}
