import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_status_badge.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:deliverzler/features/delivery/presentation/screens/create_delivery_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/customer_home_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/rider_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('AppStatusBadge and AppCard render properly', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            onTap: () => tapped = true,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #1042'),
                AppStatusBadge(status: AppStatusType.inTransit),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('In Transit'), findsOneWidget);
    await tester.tap(find.text('Order #1042'));
    expect(tapped, isTrue);
  });

  testWidgets(
    'CustomerHomeScreen displays greeting, CTA, and active delivery',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: CustomerHomeScreen())),
      );

      expect(find.text('Send a Parcel Anywhere'), findsOneWidget);
      expect(find.text('Create Delivery'), findsOneWidget);
      expect(find.text('Active Delivery'), findsOneWidget);
      expect(find.text('DLV-2026-1042'), findsWidgets);
    },
  );

  testWidgets('CreateDeliveryScreen validates Step 1 before advancing', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CreateDeliveryScreen()));

    expect(find.text('Step 1 of 6'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pump();

    // Validation should keep us on Step 1 and display error text
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('Street address is required.'), findsOneWidget);
  });

  testWidgets('RiderDashboardScreen toggles availability status', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RiderDashboardScreen()));

    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets(
    'AdminShellScreen adapts to wide web layout with NavigationRail',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = GoRouter(
        initialLocation: '/admin',
        routes: [
          ShellRoute(
            builder: (context, state, child) => AdminShellScreen(child: child),
            routes: [
              GoRoute(
                path: '/admin',
                builder: (context, state) => const AdminDashboardScreen(),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Weekly Delivery Analytics'), findsOneWidget);
    },
  );
}
