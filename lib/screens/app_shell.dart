import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'missions_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  final Set<int> _visited = {0};

  void _onTabTap(int index) {
    setState(() {
      _visited.add(index);
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // GoogleMap uses a native Android SurfaceView that renders above Flutter's
    // layer and cannot be hidden by IndexedStack's Offstage mechanism. When
    // MapScreen is kept alive while another tab is active, the native surface
    // covers the entire screen and intercepts all touches. Removing MapScreen
    // from the tree entirely when not on the map tab destroys the native view
    // and lets the other screens receive input normally.
    Widget buildChild(int index, Widget screen) {
      if (index == 0 && _selectedIndex != 0) return const SizedBox.shrink();
      return _visited.contains(index) ? screen : const SizedBox.shrink();
    }

    return IndexedStack(
      index: _selectedIndex,
      children: [
        buildChild(0, MapScreen(selectedIndex: _selectedIndex, onTabTap: _onTabTap)),
        buildChild(1, MissionsScreen(selectedIndex: _selectedIndex, onTabTap: _onTabTap)),
        buildChild(2, WalletScreen(selectedIndex: _selectedIndex, onTabTap: _onTabTap)),
        buildChild(3, ProfileScreen(selectedIndex: _selectedIndex, onTabTap: _onTabTap)),
      ],
    );
  }
}
