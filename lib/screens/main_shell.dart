import 'package:material_ui/material_ui.dart';
import 'package:cravely/screens/cart_screen.dart';
import 'package:cravely/screens/home_screen.dart';
import 'package:cravely/screens/menu_screen.dart';
import 'package:cravely/screens/profile_screen.dart';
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
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onNavigateTab: _selectTab),
          const MenuScreen(),
          CartScreen(onExploreMenu: () => _selectTab(1)),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _selectTab,
      ),
    );
  }
}
