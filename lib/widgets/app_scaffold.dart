import 'package:flutter/material.dart';
import 'adaptive_navigation.dart';

class AppScaffold extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onNavigationChanged;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final List<NavigationItem> navigationItems;
  final FloatingActionButton? floatingActionButton;

  const AppScaffold({
    Key? key,
    required this.selectedIndex,
    required this.onNavigationChanged,
    required this.body,
    required this.navigationItems,
    this.appBar,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: appBar,
      body: isMobile
          ? body
          : Row(
              children: [
                AdaptiveNavigation(
                  selectedIndex: selectedIndex,
                  onNavigationChanged: onNavigationChanged,
                  navigationItems: navigationItems,
                  isRail: true,
                ),
                Expanded(child: body),
              ],
            ),
      bottomNavigationBar: isMobile
          ? AdaptiveNavigation(
              selectedIndex: selectedIndex,
              onNavigationChanged: onNavigationChanged,
              navigationItems: navigationItems,
              isRail: false,
            )
          : null,
      floatingActionButton: floatingActionButton,
    );
  }
}
