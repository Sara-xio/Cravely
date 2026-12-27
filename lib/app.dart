import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/theme/app_theme.dart';
import 'package:cravely/screens/main_shell.dart';
import 'package:cravely/state/cart_controller.dart';

/// Top-level application widget for Cravely, providing shared [CartController]
/// and initializing persisted local cart & order history on startup.
class CravelyApp extends StatefulWidget {
  const CravelyApp({
    super.key,
    this.cartController,
  });

  final CartController? cartController;

  @override
  State<CravelyApp> createState() => _CravelyAppState();
}

class _CravelyAppState extends State<CravelyApp> {
  late final CartController _cartController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.cartController == null;
    _cartController = widget.cartController ?? CartController();
    _cartController.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _cartController.dispose();
    }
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
