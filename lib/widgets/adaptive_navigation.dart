import 'package:flutter/material.dart';

class NavigationItem {
  final IconData icon;
  final String label;
  final int index;

  NavigationItem({
    required this.icon,
    required this.label,
    required this.index,
  });
}

class AdaptiveNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onNavigationChanged;
  final List<NavigationItem> navigationItems;
  final bool isRail;

  const AdaptiveNavigation({
    Key? key,
    required this.selectedIndex,
    required this.onNavigationChanged,
    required this.navigationItems,
    required this.isRail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isRail) {
      return NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onNavigationChanged,
        extended: MediaQuery.of(context).size.width > 1024,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        useIndicator: true,
        indicatorColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        destinations: navigationItems
            .map(
              (item) => NavigationRailDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.icon),
                label: Text(item.label),
              ),
            )
            .toList(),
      );
    } else {
      return BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onNavigationChanged,
        items: navigationItems
            .map(
              (item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      );
    }
  }
}
