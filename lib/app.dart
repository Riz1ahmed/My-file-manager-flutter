// Application entry scaffold: sets theme and routes to the file manager page.
import 'package:flutter/material.dart';
import 'features/file_manager/file_manager_page.dart';

/// Root widget of the app.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Builds the MaterialApp with a simple polished theme.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My File Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        listTileTheme: const ListTileThemeData(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6)),
      ),
      home: const FileManagerPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
