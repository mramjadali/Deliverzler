import 'dart:io';

import 'package:deliverzler/app/app.dart';
import 'package:deliverzler/core/theme/app_theme.dart';
import 'package:deliverzler/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/customer_home_screen.dart';
import 'package:deliverzler/features/home/presentation/screens/rider_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadRealFonts() async {
  const fontDir = r'C:\flutter\bin\cache\artifacts\material_fonts';
  final robotoFiles = [
    '$fontDir\\roboto-regular.ttf',
    '$fontDir\\roboto-medium.ttf',
    '$fontDir\\roboto-bold.ttf',
  ];

  final robotoLoader = FontLoader('Roboto');
  var hasRoboto = false;
  for (final path in robotoFiles) {
    final file = File(path);
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      robotoLoader.addFont(Future.value(ByteData.sublistView(bytes)));
      hasRoboto = true;
    }
  }
  if (hasRoboto) {
    await robotoLoader.load();
  }

  final iconFile = File('$fontDir\\materialicons-regular.otf');
  if (iconFile.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons');
    final bytes = await iconFile.readAsBytes();
    iconLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    await iconLoader.load();
  }
}

void main() {
  setUpAll(_loadRealFonts);

  Future<void> setMobileViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('capture SplashScreen screenshot', (tester) async {
    await setMobileViewport(tester);
    await tester.pumpWidget(const ProviderScope(child: DeliverzlerApp()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(DeliverzlerApp),
      matchesGoldenFile('../docs/screenshots/splash.png'),
    );
  });

  testWidgets('capture CustomerHomeScreen screenshot', (tester) async {
    await setMobileViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const CustomerHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/customer_home.png'),
    );
  });

  testWidgets('capture RiderDashboardScreen screenshot', (tester) async {
    await setMobileViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const RiderDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/rider_dashboard.png'),
    );
  });

  testWidgets('capture AdminDashboardScreen screenshot', (tester) async {
    tester.view.physicalSize = const Size(2200, 1700);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/admin_dashboard.png'),
    );
  });
}
