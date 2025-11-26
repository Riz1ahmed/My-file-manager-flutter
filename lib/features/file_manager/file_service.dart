// Service utility for file permissions, directory listing, and opening files.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

/// Static helper methods to interact with the filesystem and system viewers.
class FileService {
  /// Requests full external storage access; falls back to legacy storage.
  static Future<bool> ensurePermission() async {
    final manage = await Permission.manageExternalStorage.request();
    if (manage.isGranted) return true;
    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  /// Determines a reasonable starting directory on Android devices.
  static Future<String> resolveStartPath() async {
    final candidates = ['/storage/emulated/0', '/sdcard', '/storage'];
    for (final c in candidates) {
      final d = Directory(c);
      if (await d.exists()) return d.path;
    }
    return Directory.current.path;
  }

  /// Lists non-recursive contents of the given directory, sorted folders-first.
  static List<FileSystemEntity> listDirectory(String path) {
    final dir = Directory(path);
    final entries = dir.listSync(recursive: false, followLinks: false);
    entries.sort((a, b) {
      final ad = a is Directory;
      final bd = b is Directory;
      if (ad != bd) return ad ? -1 : 1;
      return p
          .basename(a.path)
          .toLowerCase()
          .compareTo(p.basename(b.path).toLowerCase());
    });
    return entries;
  }

  /// Opens a file using the device's default system viewer.
  static Future<OpenResult> openFile(String path) {
    return OpenFilex.open(path);
  }

  /// Returns a small info string for files (e.g., size).
  static String fileInfo(FileSystemEntity e) {
    try {
      if (e is File) {
        final size = e.lengthSync();
        return formatBytes(size);
      }
    } catch (_) {}
    return '';
  }

  /// Formats a byte count into human-readable units.
  static String formatBytes(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    var v = bytes.toDouble();
    var i = 0;
    while (v >= 1024 && i < units.length - 1) {
      v /= 1024;
      i++;
    }
    return '${v.toStringAsFixed(v < 10 && i > 0 ? 1 : 0)} ${units[i]}';
  }

  /// Chooses an icon based on common file extensions.
  static IconData getFileIcon(String filename) {

    final imageExt = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    final videoExt = ['.mp4', '.mkv', '.avi', '.mov', '.wmv'];
    final audioExt = ['.mp3', '.wav', '.flac', '.aac', '.ogg', '.m4a'];
    final docExt = ['.pdf', '.doc', '.docx', '.odt', '.xls', '.xlsx', '.ods', '.ppt', '.pptx', '.odp'];
    final archiveExt = ['.zip', '.rar', '.7z', '.tar', '.gz'];
    final textExt = ['.txt', '.md'];
    final softwareExt = ['.exe', '.apk', '.app', '.bat', '.sh'];
    final codeExt = ['.c', '.cpp', '.java', '.py', '.js', '.html', '.css', '.dart', '.rs', '.go'];


    final ext = filename.toLowerCase();
    if (imageExt.any((e) => ext.endsWith(e))) {
      return Icons.image_rounded;
    } else if (videoExt.any((e) => ext.endsWith(e))) {
      return Icons.videocam_rounded;
    } else if (audioExt.any((e) => ext.endsWith(e))) {
      return Icons.audiotrack_rounded;
    } else if (docExt.any((e) => ext.endsWith(e))) {
      return Icons.description_rounded;
    } else if (archiveExt.any((e) => ext.endsWith(e))) {
      return Icons.folder_zip_rounded;
    } else if (textExt.any((e) => ext.endsWith(e))) {
      return Icons.text_snippet_rounded;
    } else if (softwareExt.any((e) => ext.endsWith(e))) {
      return Icons.settings_rounded;
    } else if (codeExt.any((e) => ext.endsWith(e))) {
      return Icons.code_rounded;
    } else {
      return Icons.insert_drive_file_rounded;
    }
  }
}
