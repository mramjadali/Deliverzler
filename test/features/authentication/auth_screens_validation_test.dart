import 'package:deliverzler/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/login_screen.dart';
import 'package:deliverzler/features/authentication/presentation/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LoginScreen validates email and password', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    await tester.tap(find.text('Sign In as Customer'));
    await tester.pump();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates fields and supports Rider toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: RegisterScreen())),
    );

    expect(find.text('Create Customer Account'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('Submit Rider Application'), findsOneWidget);

    await tester.tap(find.text('Submit Rider Application'));
    await tester.pump();
    expect(find.text('Full name is required.'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen validates email input', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ForgotPasswordScreen())),
    );

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Email is required.'), findsOneWidget);
  });
}
