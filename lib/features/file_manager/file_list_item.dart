// Reusable list tile for a file or folder entry.
import 'package:flutter/material.dart';
import 'package:my_file_manager/features/file_manager/file_service.dart';

/// Displays a name, icon (folder or file), and a subtitle with modern design.
class FileListItem extends StatelessWidget {
  /// Entry name (basename of path).
  final String name;

  /// Whether the entry is a directory.
  final bool isDir;

  /// Additional info like size or type.
  final String subtitle;

  /// Tap handler for opening or navigating.
  final VoidCallback onTap;

  const FileListItem({
    super.key,
    required this.name,
    required this.isDir,
    required this.subtitle,
    required this.onTap,
  });

  /// Builds the enhanced, animated ListTile with better visual hierarchy.
  @override
  Widget build(BuildContext context) {
    final icon = isDir ? Icons.folder_rounded : FileService.getFileIcon(name);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icon container with background
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDir
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isDir
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Trailing icon for directories
              if (isDir)
                Icon(
                  Icons.chevron_right_rounded,
                  color: colorScheme.onSurfaceVariant,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
