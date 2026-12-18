import 'package:deliverzler/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DeliverzlerApp renders SplashScreen with environment status', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DeliverzlerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Deliverzler'), findsWidgets);
    expect(
      find.text('E-Commerce Delivery Management Platform'),
      findsOneWidget,
    );
    expect(find.text('Not configured (see FIREBASE_SETUP.md)'), findsOneWidget);
    expect(
      find.text('Not configured (see GOOGLE_MAPS_SETUP.md)'),
      findsOneWidget,
    );
  });
}
