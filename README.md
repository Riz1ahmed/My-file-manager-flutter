# My File Manager (Flutter)

Simple, polished Android file manager built with Flutter. It requests full files access, lists folders and files, lets you navigate into directories, and opens files using the device’s system viewer.

## Features
- Requests storage permissions, including Android 11+ “All files access”
- Lists folders and files, folders-first and alphabetically
- Navigates into folders and back to parent
- Opens files via the system’s default apps
- Pull-to-refresh for the current directory

## Requirements
- Flutter SDK installed and configured
- Android SDK with an emulator or a physical device

## Getting Started
1. Install dependencies:
   - `flutter pub get`
2. Run on an emulator or device:
   - `flutter run`
3. On first launch, tap “Grant Access” and approve file access.
   - On Android 11+, if the system dialog doesn’t appear, manually grant “All files access” in Settings → Apps → My File Manager → Special app access → All files access.

## Permissions
This app uses:
- `MANAGE_EXTERNAL_STORAGE` for Android 11+ “All files access”
- `READ_EXTERNAL_STORAGE` and `WRITE_EXTERNAL_STORAGE` (legacy; write is limited to API ≤29)
- `android:requestLegacyExternalStorage="true"` for API 29 compatibility

Manifest: `android/app/src/main/AndroidManifest.xml`

## Project Structure
```
lib/
  main.dart                              # Entry point
  app.dart                               # App scaffold and theme
  features/
    file_manager/
      file_manager_page.dart             # UI + behavior for browsing
      file_service.dart                  # Permissions, listing, open file
      widgets/
        file_list_item.dart              # Reusable item tile
```

## How It Works
- Permission flow: requests `MANAGE_EXTERNAL_STORAGE` and falls back to `storage` permission.
- Start path: resolves to common Android storage roots like `/storage/emulated/0`.
- Listing: non-recursive listing, folders sorted first, then files alphabetically.
- Navigation: AppBar Home navigates to start path; Up goes to parent. Android back uses `PopScope` to navigate up when possible.
- Opening files: uses `open_filex` to hand off to system apps.

## Key Files
- App entry and theme: `lib/app.dart`
- File manager page: `lib/features/file_manager/file_manager_page.dart`
- File operations: `lib/features/file_manager/file_service.dart`
- List item widget: `lib/features/file_manager/widgets/file_list_item.dart`

## Troubleshooting
- Build/download failures from Gradle (SSL/Connection reset):
  - Check network and proxy settings. If behind a proxy, set them in `android/gradle.properties`:
    - `systemProp.http.proxyHost=<host>` / `systemProp.http.proxyPort=<port>`
    - `systemProp.https.proxyHost=<host>` / `systemProp.https.proxyPort=<port>`
  - On some Windows setups, add: `org.gradle.jvmargs=-Djavax.net.ssl.trustStoreType=Windows-ROOT`
  - Run: `flutter clean && flutter pub get && flutter run`

## Notes
- Android 11+ may require manually granting “All files access”.
- Some file types need suitable apps installed to open.

## Next Steps
- Breadcrumbs for path segments
- Sorting options (name/date/size)
- Search
- Basic file actions (rename/delete/move) with confirmations

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
