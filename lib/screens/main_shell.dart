import 'package:material_ui/material_ui.dart';
import 'package:cravely/screens/cart_screen.dart';
import 'package:cravely/screens/home_screen.dart';
import 'package:cravely/screens/menu_screen.dart';
import 'package:cravely/screens/profile_screen.dart';
import 'package:cravely/state/cart_controller.dart';
import 'package:cravely/widgets/custom_bottom_nav.dart';

/// Root navigation shell managing the four primary Cravely tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onNavigateTab: _selectTab),
          MenuScreen(onOpenCart: () => _selectTab(2)),
          CartScreen(
            onExploreMenu: () => _selectTab(1),
            onBackToHome: () => _selectTab(0),
          ),
          ProfileScreen(
            onExploreMenu: () => _selectTab(1),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        cartCount: cart.totalItemCount,
        onTap: _selectTab,
      ),
    );
  }
}
