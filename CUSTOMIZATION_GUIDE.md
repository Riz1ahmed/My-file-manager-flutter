# UI Customization Guide

## Quick Customization Tips

### 🎨 Change Color Scheme

**Location**: `lib/app.dart`

```dart
// Current: Blue theme
seedColor: const Color(0xFF2196F3),

// Try these alternatives:
seedColor: const Color(0xFF4CAF50),  // Green
seedColor: const Color(0xFF9C27B0),  // Purple
seedColor: const Color(0xFFFF5722),  // Orange
seedColor: const Color(0xFFE91E63),  // Pink
seedColor: const Color(0xFF00BCD4),  // Cyan
```

---

### 📐 Adjust Border Radius

**Location**: `lib/app.dart` and `lib/features/file_manager/file_list_item.dart`

```dart
// Cards and buttons
BorderRadius.circular(12)  // Current

// Alternatives:
BorderRadius.circular(8)   // Less rounded
BorderRadius.circular(16)  // More rounded
BorderRadius.circular(20)  // Very rounded
```

---

### 📏 Change Card Spacing

**Location**: `lib/app.dart` - Card Theme

```dart
// Current spacing
margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),

// More compact
margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),

// More spacious
margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
```

---

### 🔤 Adjust Typography

**Location**: `lib/features/file_manager/file_list_item.dart`

```dart
// File name text
style: Theme.of(context).textTheme.bodyLarge?.copyWith(
  fontWeight: FontWeight.w500,  // Current: Medium
  // Try:
  fontWeight: FontWeight.w600,  // Semi-bold
  fontWeight: FontWeight.bold,  // Bold
),
```

---

### 🎯 Icon Sizes

**Location**: `lib/features/file_manager/file_list_item.dart`

```dart
// Icon container size
width: 48,   // Current
height: 48,

// Icon size
size: 28,    // Current

// Smaller variant:
width: 40, height: 40, size: 24

// Larger variant:
width: 56, height: 56, size: 32
```

---

### 🎨 Folder Icon Colors

**Location**: `lib/features/file_manager/file_list_item.dart`

```dart
// Current: Uses primary container
color: isDir 
    ? colorScheme.primaryContainer      // Background
    : colorScheme.surfaceContainerHighest,

// Icon color
color: isDir 
    ? colorScheme.onPrimaryContainer    // Icon
    : colorScheme.onSurfaceVariant,

// Custom amber folders (like before):
color: isDir ? Colors.amber.withOpacity(0.2) : ...
Icon(... color: isDir ? Colors.amber : ...)
```

---

### 📱 App Bar Customization

**Location**: `lib/features/file_manager/file_manager_page.dart`

```dart
// App bar title
title: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text('File Manager'),  // Change main title
    if (_permissionGranted && _currentPath.isNotEmpty)
      Text(
        p.basename(_currentPath),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
  ],
),
```

---

### 🔍 Search Bar Styling

**Location**: `lib/features/file_manager/file_manager_page.dart`

```dart
// Search field
TextField(
  controller: _searchController,
  autofocus: true,
  decoration: const InputDecoration(
    hintText: 'Search files...',  // Change hint text
    border: InputBorder.none,
    // Add prefix icon:
    // prefixIcon: Icon(Icons.search),
  ),
  onChanged: (value) {
    setState(() {
      _searchQuery = value;
    });
  },
),
```

---

### 📂 Path Breadcrumb Styling

**Location**: `lib/features/file_manager/file_manager_page.dart`

```dart
Container(
  width: double.infinity,
  padding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,  // Adjust height
  ),
  color: colorScheme.surfaceContainerHighest,  // Change background
  child: Row(
    children: [
      Icon(
        Icons.folder_outlined,  // Change icon
        size: 20,  // Adjust size
        color: colorScheme.primary,
      ),
      // ...
    ],
  ),
),
```

---

### 🎭 Empty State Customization

**Location**: `lib/features/file_manager/file_manager_page.dart`

```dart
// Icon
Icon(
  _isSearching ? Icons.search_off_rounded : Icons.folder_open_rounded,
  size: 80,  // Adjust size (try 64, 96, 120)
  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
),

// Text
Text(
  _isSearching ? 'No files found' : 'This folder is empty',
  style: Theme.of(context).textTheme.titleMedium?.copyWith(
    color: colorScheme.onSurfaceVariant,
    fontSize: 18,  // Adjust size
  ),
),
```

---

### 🔐 Permission Screen Customization

**Location**: `lib/features/file_manager/file_manager_page.dart`

```dart
// Icon container
Container(
  padding: const EdgeInsets.all(24),  // Adjust padding
  decoration: BoxDecoration(
    color: colorScheme.primaryContainer,  // Change color
    shape: BoxShape.circle,  // Or: BorderRadius.circular(24)
  ),
  child: Icon(
    Icons.folder_open_rounded,  // Change icon
    size: 64,  // Adjust size
    color: colorScheme.onPrimaryContainer,
  ),
),

// Button
FilledButton.icon(
  onPressed: () async { /* ... */ },
  icon: const Icon(Icons.check_circle_outline_rounded),
  label: const Text('Grant Access'),  // Change text
  // Try: TonedButton.icon, ElevatedButton.icon, OutlinedButton.icon
),
```

---

## Advanced Customizations

### Add Gradient Background

```dart
// In build method, wrap Scaffold body with Container
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        colorScheme.surface,
        colorScheme.surfaceContainerLow,
      ],
    ),
  ),
  child: /* existing body */,
)
```

---

### Add File Type Badges

In `file_list_item.dart`, add a badge to file icons:

```dart
Stack(
  children: [
    Container(/* existing icon container */),
    if (!isDir)
      Positioned(
        right: 0,
        bottom: 0,
        child: Container(
          padding: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, size: 12, color: Colors.white),
        ),
      ),
  ],
)
```

---

### Add Animations

Add hero animation for navigation:

```dart
Hero(
  tag: e.path,
  child: Icon(icon, /* ... */),
)
```

Add fade-in animation:

```dart
AnimatedOpacity(
  opacity: _loading ? 0 : 1,
  duration: Duration(milliseconds: 300),
  child: /* file list */,
)
```

---

### Add Context Menu (Long Press)

In `file_list_item.dart`:

```dart
final VoidCallback? onLongPress;  // Add to constructor

InkWell(
  onTap: onTap,
  onLongPress: onLongPress,  // Add this
  /* ... */
)
```

Then in file_manager_page.dart:

```dart
FileListItem(
  /* ... */
  onLongPress: () {
    showModalBottomSheet(
      context: context,
      builder: (context) => /* menu options */,
    );
  },
)
```

---

## Tips for Testing

1. **Test Dark Mode**: Change your system theme to see dark mode
2. **Test Search**: Type in various search terms
3. **Test Navigation**: Navigate through multiple folders
4. **Test Permissions**: Uninstall and reinstall to test permission flow
5. **Test Empty States**: Navigate to empty folders
6. **Test Large Lists**: Open folders with many files to test performance

---

## Performance Optimization

### Lazy Loading (for large directories)

```dart
ListView.builder(
  itemCount: filteredItems.length,
  itemBuilder: (context, index) {
    // Already using builder - good!
    // Add cacheExtent for better scrolling:
    cacheExtent: 500.0,
  },
)
```

### Virtualized Lists

For huge directories (1000+ files), consider using:
- `ListView.builder` ✅ (Already done!)
- Add pagination if needed

---

## Accessibility Improvements

### Semantic Labels

```dart
Semantics(
  label: 'Folder: $name',
  child: FileListItem(/* ... */),
)
```

### Screen Reader Support

```dart
Icon(
  icon,
  semanticLabel: isDir ? 'Folder' : 'File',
  /* ... */
)
```

---

## Next Feature Ideas

1. **Grid View Toggle**: Switch between list and grid
2. **File Preview**: Preview images inline
3. **Sorting Options**: Sort by name, date, size
4. **Favorites**: Bookmark frequently used folders
5. **Recent Files**: Quick access to recent files
6. **File Actions**: Copy, move, delete, rename
7. **Share**: Share files with other apps
8. **Storage Info**: Show available space
9. **Hidden Files**: Toggle to show/hide hidden files
10. **Multi-Select**: Select multiple files

---

## Resources

- [Material Design 3](https://m3.material.io/)
- [Flutter Widgets](https://docs.flutter.dev/ui/widgets)
- [Material Color Tool](https://m2.material.io/design/color/the-color-system.html#tools-for-picking-colors)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)

---

**Happy Customizing! 🎨**

