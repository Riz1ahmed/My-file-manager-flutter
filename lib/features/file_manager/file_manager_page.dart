// Main page for browsing directories and opening files.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:open_filex/open_filex.dart';
import 'file_service.dart';
import 'file_list_item.dart';

/// Stateful page that handles permissions, directory loading, and navigation.
class FileManagerPage extends StatefulWidget {
  const FileManagerPage({super.key});

  @override
  State<FileManagerPage> createState() => _FileManagerPageState();
}

/// State for [FileManagerPage].
class _FileManagerPageState extends State<FileManagerPage> {
  /// Whether storage permission has been granted.
  bool _permissionGranted = false;

  /// Currently displayed path.
  String _currentPath = '';

  /// Current directory items.
  List<FileSystemEntity> _items = const [];

  /// Whether a directory load is in progress.
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// Initializes permission and loads the start directory.
  Future<void> _init() async {
    _permissionGranted = await FileService.ensurePermission();
    if (!mounted) return;
    setState(() {});
    if (_permissionGranted) {
      _currentPath = await FileService.resolveStartPath();
      await _loadDirectory(_currentPath);
    }
  }

  /// Loads entries of a given directory and updates the UI state.
  Future<void> _loadDirectory(String path) async {
    setState(() {
      _loading = true;
    });
    try {
      final entries = FileService.listDirectory(path);
      setState(() {
        _currentPath = path;
        _items = entries;
      });
    } on FileSystemException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to access this folder')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  /// Opens a file using the system viewer.
  Future<void> _openFile(String path) async {
    final result = await FileService.openFile(path);
    if (result.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cannot open this file')));
    }
  }

  /// Navigates to the parent directory if possible.
  Future<void> _navigateUp() async {
    if (_permissionGranted &&
        _currentPath != '/' &&
        p.dirname(_currentPath) != _currentPath) {
      final parent = p.dirname(_currentPath);
      await _loadDirectory(parent);
    }
  }

  @override

  /// Builds the page with app bar actions and the listing UI.
  Widget build(BuildContext context) {
    final atRoot =
        _currentPath == '/' || p.dirname(_currentPath) == _currentPath;
    return PopScope(
      canPop: !atRoot,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _navigateUp();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_permissionGranted ? _currentPath : 'My File Manager'),
          actions: _permissionGranted
              ? [
                  IconButton(
                    icon: const Icon(Icons.home_rounded),
                    onPressed: () async {
                      final start = await FileService.resolveStartPath();
                      await _loadDirectory(start);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded),
                    onPressed: () async {
                      final parent = p.dirname(_currentPath);
                      await _loadDirectory(parent);
                    },
                  ),
                ]
              : null,
        ),
        body: _permissionGranted
            ? _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _loadDirectory(_currentPath),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final e = _items[index];
                        final name = p.basename(e.path);
                        final isDir = e is Directory;
                        final subtitle =
                            isDir ? 'Folder' : FileService.fileInfo(e);
                        return FileListItem(
                          name: name,
                          isDir: isDir,
                          subtitle: subtitle,
                          onTap: () async {
                            if (isDir) {
                              await _loadDirectory(e.path);
                            } else {
                              await _openFile(e.path);
                            }
                          },
                        );
                      },
                    ),
                  )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.folder_open_rounded, size: 80),
                    const SizedBox(height: 16),
                    const Text('Allow file access to continue'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () async {
                        _permissionGranted =
                            await FileService.ensurePermission();
                        if (mounted) setState(() {});
                        if (_permissionGranted) {
                          final start = await FileService.resolveStartPath();
                          await _loadDirectory(start);
                        }
                      },
                      child: const Text('Grant Access'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
