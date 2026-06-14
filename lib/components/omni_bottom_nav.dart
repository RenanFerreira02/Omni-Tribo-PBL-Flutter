import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OmniBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  const OmniBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabTap,
  });

  static final _theme = NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: greenLight,
    elevation: 0,
    iconTheme: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? const IconThemeData(color: greenPrimary, size: 22)
            : const IconThemeData(color: ink50, size: 22)),
    labelTextStyle: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? const TextStyle(fontSize: 11, color: greenPrimary, fontWeight: FontWeight.w600)
            : const TextStyle(fontSize: 11, color: ink50, fontWeight: FontWeight.normal)),
  );

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: _theme,
      child: NavigationBar(
        height: 72,
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabTap,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Mapa'),
          NavigationDestination(icon: Icon(Icons.track_changes_outlined), label: 'Missões'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Carteira'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}
