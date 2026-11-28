part of 'log_center_panel.dart';

/// Screenshot gallery of one script instance.
///
/// Screenshots live in one shared folder on the OAS side and are told apart by
/// the `<instance>_` file-name prefix, so this view simply lists what the
/// backend returns for the active instance and opens the shared folder.
class LogCenterScreenshotView extends StatelessWidget {
  /// Creates the screenshot gallery.
  const LogCenterScreenshotView({
    super.key,
    required this.controller,
    required this.scrollController,
  });

  /// Log browser controller of the active script.
  final ScriptLogBrowserController controller;

  /// Scroll controller for the gallery grid.
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.screenshotLoading.value &&
          controller.screenshotItems.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.screenshotMessage.value.isNotEmpty &&
          controller.screenshotItems.isEmpty) {
        return Center(child: Text(controller.screenshotMessage.value));
      }
      if (controller.screenshotItems.isEmpty) {
        return Center(child: Text(I18n.homeLogNoScreenshot.tr));
      }
      return Column(
        children: [
          if (controller.screenshotMessage.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                controller.screenshotMessage.value,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: Scrollbar(
              controller: scrollController,
              interactive: true,
              thumbVisibility: true,
              child: GridView.builder(
                controller: scrollController,
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.25,
                ),
                itemCount: controller.screenshotItems.length,
                itemBuilder: (context, index) {
                  final item = controller.screenshotItems[index];
                  return LogCenterScreenshotCard(
                    controller: controller,
                    item: item,
                    url: ApiClient().buildScriptScreenshotUrl(
                      controller.scriptName,
                      item.name,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      );
    });
  }
}

/// Asks for a retention window and deletes older screenshots.
Future<void> _showScreenshotCleanupDialog(
  BuildContext context,
  ScriptLogBrowserController controller,
) async {
  final days = await showDialog<int>(
    context: context,
    builder: (_) => const _ScreenshotCleanupDialog(),
  );
  if (days == null) {
    return;
  }
  final result = await controller.cleanupScreenshots(olderThanDays: days);
  if (result == null) {
    return;
  }
  Get.snackbar(
    I18n.tip.tr,
    '${I18n.homeScreenshotCleanupDone.tr} ${result.removed}',
    duration: const Duration(seconds: 2),
  );
}

/// Retention picker: presets plus a custom day count.
class _ScreenshotCleanupDialog extends StatefulWidget {
  const _ScreenshotCleanupDialog();

  @override
  State<_ScreenshotCleanupDialog> createState() =>
      _ScreenshotCleanupDialogState();
}

class _ScreenshotCleanupDialogState extends State<_ScreenshotCleanupDialog> {
  static const List<int> _presets = [7, 30, 90];

  final TextEditingController _daysController = TextEditingController(
    text: '30',
  );
  int _selectedPreset = 30;

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  int? get _days {
    final value = int.tryParse(_daysController.text.trim());
    if (value == null || value < 1 || value > 3650) {
      return null;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(I18n.homeScreenshotCleanupTitle.tr),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final preset in _presets)
                ChoiceChip(
                  label: Text('$preset ${I18n.day.tr}'),
                  selected: _selectedPreset == preset,
                  onSelected: (_) => setState(() {
                    _selectedPreset = preset;
                    _daysController.text = '$preset';
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: I18n.homeScreenshotCleanupKeepDays.tr,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(
            I18n.homeScreenshotCleanupHint.tr,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(I18n.cancel.tr),
        ),
        FilledButton(
          onPressed: _days == null
              ? null
              : () => Navigator.of(context).pop(_days),
          child: Text(I18n.confirm.tr),
        ),
      ],
    );
  }
}
