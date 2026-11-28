part of 'log_center_panel.dart';

/// One screenshot tile: thumbnail, file name, size/time and folder shortcut.
///
/// Tapping the tile opens the very same viewer used by error screenshots
/// (100% pixel mapping), which is what annotator material work needs.
class LogCenterScreenshotCard extends StatelessWidget {
  /// Creates one screenshot tile.
  const LogCenterScreenshotCard({
    super.key,
    required this.controller,
    required this.item,
    required this.url,
  });

  /// Log browser controller of the active script.
  final ScriptLogBrowserController controller;

  /// Screenshot file entry.
  final ScriptScreenshotItem item;

  /// Absolute image URL.
  final String url;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => LogCenterErrorImageViewer.show(
          context,
          url: url,
          title: item.name,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: colors.surfaceContainerHighest,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          '${_formatSize(item.size)} · ${_formatTime(item.createdAt)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: I18n.homeLogOpenLogFolder.tr,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    onPressed: controller.openScreenshotDirectory,
                    icon: const Icon(Icons.folder_open_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).round()} KB';
    }
    return '$bytes B';
  }

  String _formatTime(double seconds) {
    if (seconds <= 0) {
      return '';
    }
    final time = DateTime.fromMillisecondsSinceEpoch((seconds * 1000).round());
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}';
  }
}
