import 'package:deliverzler/core/utils/validators.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_empty_state.dart';
import 'package:deliverzler/core/widgets/app_error_widget.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppButton shows spinner and disables tap when loading', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Submit',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isFalse);
  });

  testWidgets('AppTextField validates email input', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: const AppTextField(
              label: 'Email',
              validator: Validators.email,
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'invalid-email');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('AppErrorWidget triggers retry callback', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorWidget(
            message: 'Failed to load orders.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('AppEmptyState triggers action callback', (tester) async {
    var actionCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            title: 'No Deliveries',
            message: 'Create your first delivery order.',
            actionLabel: 'Create Order',
            onAction: () => actionCalled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Create Order'));
    expect(actionCalled, isTrue);
  });
}
