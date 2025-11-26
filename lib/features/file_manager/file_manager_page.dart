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

  /// Search query for filtering files.
  String _searchQuery = '';

  /// Whether search is active.
  bool _isSearching = false;

  /// Text controller for search field.
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  /// Gets filtered items based on search query.
  List<FileSystemEntity> get _filteredItems {
    if (_searchQuery.isEmpty) return _items;
    return _items.where((item) {
      final name = p.basename(item.path).toLowerCase();
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  /// Builds the page with modern app bar, search, and enhanced listing UI.
  Widget build(BuildContext context) {
    final atRoot =
        _currentPath == '/' || p.dirname(_currentPath) == _currentPath;
    final colorScheme = Theme.of(context).colorScheme;
    final filteredItems = _filteredItems;

    return PopScope(
      canPop: !atRoot,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _navigateUp();
        }
      },
      child: Scaffold(
        appBar: _isSearching
            ? AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    setState(() {
                      _isSearching = false;
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                ),
                title: TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search files...',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                actions: [
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                    ),
                ],
              )
            : AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('File Manager'),
                    if (_permissionGranted && _currentPath.isNotEmpty)
                      Text(
                        p.basename(_currentPath),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                  ],
                ),
                actions: _permissionGranted
                    ? [
                        IconButton(
                          icon: const Icon(Icons.search_rounded),
                          onPressed: () {
                            setState(() {
                              _isSearching = true;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.home_rounded),
                          onPressed: () async {
                            final start = await FileService.resolveStartPath();
                            await _loadDirectory(start);
                          },
                        ),
                        if (!atRoot)
                          IconButton(
                            icon: const Icon(Icons.arrow_upward_rounded),
                            onPressed: _navigateUp,
                          ),
                      ]
                    : null,
              ),
        body: _permissionGranted
            ? _loading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Loading...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  )
                : filteredItems.isEmpty
                    ? _buildEmptyState(context)
                    : Column(
                        children: [
                          // Path breadcrumb
                          if (!_isSearching)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              color: colorScheme.surfaceContainerHighest,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.folder_outlined,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _currentPath,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: colorScheme.onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // File count badge
                          if (!_isSearching)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Text(
                                '${filteredItems.length} ${filteredItems.length == 1 ? 'item' : 'items'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          // File list
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: () => _loadDirectory(_currentPath),
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: filteredItems.length,
                                itemBuilder: (context, index) {
                                  final e = filteredItems[index];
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
                                        // Clear search when navigating
                                        setState(() {
                                          _isSearching = false;
                                          _searchQuery = '';
                                          _searchController.clear();
                                        });
                                      } else {
                                        await _openFile(e.path);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      )
            : _buildPermissionScreen(context),
      ),
    );
  }

  /// Builds the empty state when no files are found.
  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isSearching ? Icons.search_off_rounded : Icons.folder_open_rounded,
            size: 80,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            _isSearching ? 'No files found' : 'This folder is empty',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _isSearching
                ? 'Try a different search term'
                : 'No files or folders here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }

  /// Builds the permission request screen.
  Widget _buildPermissionScreen(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 64,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Storage Access Required',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'To browse and manage your files, please grant storage access permission.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () async {
                _permissionGranted = await FileService.ensurePermission();
                if (mounted) setState(() {});
                if (_permissionGranted) {
                  final start = await FileService.resolveStartPath();
                  await _loadDirectory(start);
                }
              },
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Grant Access'),
            ),
          ],
        ),
      ),
    );
  }
}
