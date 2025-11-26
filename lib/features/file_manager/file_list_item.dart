// Reusable list tile for a file or folder entry.
import 'package:flutter/material.dart';
import 'package:my_file_manager/features/file_manager/file_service.dart';

/// Displays a name, icon (folder or file), and a subtitle.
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

  /// Builds the themed ListTile.
  @override
  Widget build(BuildContext context) {
    final icon = isDir ? Icons.folder_rounded : FileService.getFileIcon(name);
    return ListTile(
      leading: Icon(icon, color: isDir ? Colors.amber : null, size: 32),
      title: Text(name),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}
