part of 'script_log_browser_controller.dart';

extension ScriptLogBrowserScreenshotsX on ScriptLogBrowserController {
  /// Loads the screenshot list of this instance.
  ///
  /// [reset] clears the current list before requesting, used by explicit refresh.
  Future<void> loadScreenshotList({bool reset = false}) async {
    final requestId = ++_screenshotRequestId;
    if (reset) {
      screenshotItems.clear();
    }
    screenshotLoading.value = true;
    screenshotMessage.value = '';
    try {
      final page = await ApiClient().getScriptScreenshots(scriptName);
      if (requestId != _screenshotRequestId) {
        return;
      }
      screenshotItems.assignAll(page);
    } catch (e) {
      if (requestId != _screenshotRequestId) {
        return;
      }
      screenshotMessage.value = I18n.homeScreenshotLoadFailed.tr;
    } finally {
      if (requestId == _screenshotRequestId) {
        screenshotLoading.value = false;
      }
    }
  }

  /// Reloads the screenshot list, used by the toolbar refresh action.
  Future<void> refreshScreenshots() => loadScreenshotList(reset: true);

  /// Deletes screenshots older than [olderThanDays] (by file name date).
  Future<ScriptScreenshotCleanup?> cleanupScreenshots({
    int olderThanDays = 30,
  }) async {
    final result = await ApiClient().cleanupScriptScreenshots(
      scriptName,
      olderThanDays: olderThanDays,
    );
    if (result != null) {
      await loadScreenshotList(reset: true);
    }
    return result;
  }

  /// Reveals the shared screenshot folder on the OAS machine.
  ///
  /// All instances share one folder and are told apart by the file-name prefix,
  /// so this opens `log/screenshot` rather than a per-instance directory.
  Future<void> openScreenshotDirectory() async {
    final root =
        (GetStorage().read<String>(StorageKey.rootPathServer.name) ?? '')
            .trim();
    if (root.isEmpty) {
      _showMissingLogFolder();
      return;
    }
    final opened = await revealPathInFileManager(_joinScreenshotPath(root));
    if (!opened) {
      _showMissingLogFolder();
    }
  }

  /// Joins the OAS root with `log/screenshot` using the root's separator.
  String _joinScreenshotPath(String root) {
    final separator = root.contains('\\') ? '\\' : '/';
    final trimmed = root.endsWith('\\') || root.endsWith('/')
        ? root.substring(0, root.length - 1)
        : root;
    return '$trimmed${separator}log${separator}screenshot';
  }
}
