import 'package:get/get.dart';

/// One-shot cross-widget request: open the screenshot tab of a script.
///
/// The capture button lives in the workbench header while the log center tab
/// lives deep inside [LogCenterPanel]; both sides only share this tiny bus.
class ScreenshotTabRequest {
  ScreenshotTabRequest._();

  /// Global instance.
  static final ScreenshotTabRequest instance = ScreenshotTabRequest._();

  /// Script whose screenshot tab should be opened next.
  final scriptName = RxnString();

  /// Requests the screenshot tab for [name].
  void request(String name) {
    scriptName.value = name;
  }

  /// Consumes the pending request when it targets [name].
  bool consume(String name) {
    if (scriptName.value != name) {
      return false;
    }
    scriptName.value = null;
    return true;
  }
}
