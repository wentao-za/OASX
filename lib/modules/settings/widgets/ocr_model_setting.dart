import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:oasx/modules/settings/controllers/settings_controller.dart';
import 'package:oasx/modules/settings/widgets/setting_item.dart';
import 'package:oasx/translation/i18n_content.dart';

/// 顺序即界面展示顺序：标准在前，精简在后。
const List<String> _ocrModelValues = ['medium', 'small'];

String ocrModelLabel(String value) {
  switch (value) {
    case 'small':
      return I18n.ocrModelLightweight.tr;
    case 'medium':
      return I18n.ocrModelStandard.tr;
    default:
      return value;
  }
}

/// 构造设置页里的一行。必须是 `SettingItem` 本身，因为 `SettingCard.items`
/// 的类型是 `List<SettingItem>`，包一层自定义 Widget 会编译不过。
SettingItem buildOcrModelSettingItem() {
  return SettingItem(
    left: Text(I18n.ocrModel.tr),
    right: const _OcrModelValue(),
    onTap: showOcrModelPicker,
  );
}

class _OcrModelValue extends StatefulWidget {
  const _OcrModelValue();

  @override
  State<_OcrModelValue> createState() => _OcrModelValueState();
}

class _OcrModelValueState extends State<_OcrModelValue> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final controller = Get.find<SettingsController>();
      if (!controller.ocrModelLoaded.value) {
        controller.loadOcrModelSetting();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    return Obx(
      () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (controller.ocrModelSaving.value)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Text(ocrModelLabel(controller.ocrModel.value)),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    );
  }
}

Future<void> showOcrModelPicker() async {
  final controller = Get.find<SettingsController>();
  final current = controller.ocrModel.value;
  final helpStyle = Get.context?.textTheme.bodySmall;
  final picked = await Get.dialog<String>(
    AlertDialog(
      title: Text(I18n.ocrModel.tr),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(I18n.ocrModelHelp.tr, style: helpStyle),
          const SizedBox(height: 12),
          ..._ocrModelValues.map(
            (value) => SimpleDialogOption(
              onPressed: () => Get.back(result: value),
              child: Row(
                children: [
                  Icon(
                    value == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ocrModelLabel(value))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(I18n.ocrModelRestartHint.tr, style: helpStyle),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text(I18n.cancel.tr),
        ),
      ],
    ),
  );
  if (picked == null || picked == current) {
    return;
  }
  await controller.updateOcrModel(picked);
}
