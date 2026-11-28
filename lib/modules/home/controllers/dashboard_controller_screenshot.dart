part of 'dashboard_controller.dart';

extension HomeDashboardScreenshotX on HomeDashboardController {
  /// 截取指定实例的原生分辨率画面，成功后跳到该实例的「截图」栏。
  ///
  /// 守卫由后端判定并经 ws 下发到 [ScriptModel.screenshotAllowed]：
  /// 模拟器实例运行中时按钮已置灰，这里再兜一层防连点与提示。
  Future<void> captureScreenshot(String scriptName) async {
    final name = scriptName.trim();
    if (name.isEmpty || screenshotInFlight.contains(name)) {
      return;
    }
    final model = _scriptService.scriptModelMap[name];
    if (model != null && !model.screenshotAllowed.value) {
      final reason = model.screenshotReason.value.trim();
      Get.snackbar(
        I18n.screenshot.tr,
        reason.isEmpty ? I18n.screenshotUnavailable.tr : reason,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    screenshotInFlight.add(name);
    try {
      final capture = await ApiClient().captureScriptScreenshot(name);
      if (capture == null) {
        return;
      }
      final size = capture.width > 0 && capture.height > 0
          ? ' ${capture.width}x${capture.height}'
          : '';
      Get.snackbar(
        I18n.screenshot.tr,
        '${I18n.screenshotSaved.tr}$size',
        duration: const Duration(seconds: 2),
      );
      // 截完立刻看：切到该实例的截图栏（面板内部会重新拉列表）
      ScreenshotTabRequest.instance.request(name);
    } finally {
      screenshotInFlight.remove(name);
    }
  }
}
