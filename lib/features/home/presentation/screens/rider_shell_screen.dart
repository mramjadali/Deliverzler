import 'package:deliverzler/core/router/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Role-specific bottom navigation shell for Delivery Riders.
class RiderShellScreen extends StatelessWidget {
  const RiderShellScreen({required this.child, super.key});

  final Widget child;

  static int _indexForLocation(String location) {
    if (location.startsWith(RoutePaths.riderAssignments)) return 1;
    if (location.startsWith(RoutePaths.riderHistory)) return 2;
    if (location.startsWith(RoutePaths.riderProfile)) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _indexForLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(RoutePaths.riderDashboard);
            case 1:
              context.go(RoutePaths.riderAssignments);
            case 2:
              context.go(RoutePaths.riderHistory);
            case 3:
              context.go(RoutePaths.riderProfile);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Assignments',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
