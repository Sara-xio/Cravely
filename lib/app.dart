import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/theme/app_theme.dart';
import 'package:cravely/screens/main_shell.dart';
import 'package:cravely/state/cart_controller.dart';

/// Top-level application widget for Cravely, providing shared [CartController].
class CravelyApp extends StatefulWidget {
  const CravelyApp({super.key});

  @override
  State<CravelyApp> createState() => _CravelyAppState();
}

class _CravelyAppState extends State<CravelyApp> {
  final CartController _cartController = CartController();

  @override
  void dispose() {
    _cartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CartScope(
      controller: _cartController,
      child: MaterialApp(
        title: 'Cravely',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainShell(),
      ),
    );
  }
}
