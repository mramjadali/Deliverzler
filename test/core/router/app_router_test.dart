import 'package:deliverzler/app/app.dart';
import 'package:deliverzler/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('navigates from Splash to Home and handles unknown routes', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DeliverzlerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Customer Home shell via button
    await tester.tap(find.text('Customer Workspace'));
    await tester.pumpAndSettle();
    expect(find.text('Send a Parcel Anywhere'), findsOneWidget);

    // Navigate to an unknown route
    container.read(appRouterProvider).go('/non-existent-route');
    await tester.pumpAndSettle();
    expect(find.text('Route not found'), findsOneWidget);
    expect(
      find.text('No route matches "/non-existent-route".'),
      findsOneWidget,
    );
  });
}
