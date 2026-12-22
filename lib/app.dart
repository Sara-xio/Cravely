import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/theme/app_theme.dart';
import 'package:cravely/screens/main_shell.dart';

/// Top-level application widget for Cravely.
class CravelyApp extends StatelessWidget {
  const CravelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cravely',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
