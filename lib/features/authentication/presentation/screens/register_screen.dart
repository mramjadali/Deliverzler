import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/utils/validators.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Public registration screen for Customers and pending Delivery Riders.
///
/// Admin accounts can never be created through public registration.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _registerAsRider = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final config = ref.read(appConfigProvider);
    if (!config.isFirebaseConfigured) {
      AppSnackbar.show(
        context,
        message: 'Configure Firebase first (see FIREBASE_SETUP.md).',
        type: AppSnackbarType.warning,
      );
      return;
    }

    final failure = await ref
        .read(authStateProvider.notifier)
        .register(
          fullName: _nameController.text,
          email: _emailController.text,
          phoneNumber: _phoneController.text,
          password: _passwordController.text,
          registerAsRider: _registerAsRider,
        );

    if (!mounted) return;
    if (failure != null) {
      AppSnackbar.show(
        context,
        message: failure.message,
        type: AppSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = ref.watch(appConfigProvider);
    final isLoading = ref.watch(authStateProvider).status == AuthStatus.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.login),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (!config.isFirebaseConfigured) ...[
                  const AppPreviewBanner(
                    message:
                        'Firebase not configured — registration requires FIREBASE_SETUP.md.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Create Account', style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sign up as a Customer or apply as a Delivery Rider.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Full Name',
                          controller: _nameController,
                          prefixIcon: const Icon(Icons.person_outline),
                          enabled: !isLoading,
                          validator: (v) => Validators.requiredField(
                            v,
                            fieldName: 'Full name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Email Address',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.email_outlined),
                          enabled: !isLoading,
                          validator: Validators.email,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(Icons.phone_outlined),
                          enabled: !isLoading,
                          validator: (v) => Validators.requiredField(
                            v,
                            fieldName: 'Phone number',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Password',
                          controller: _passwordController,
                          obscureText: _obscure,
                          prefixIcon: const Icon(Icons.lock_outline),
                          enabled: !isLoading,
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                          validator: Validators.password,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Apply as Delivery Rider'),
                          subtitle: const Text(
                            'Rider accounts require admin approval before accepting jobs.',
                          ),
                          value: _registerAsRider,
                          onChanged: isLoading
                              ? null
                              : (v) => setState(() => _registerAsRider = v),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: _registerAsRider
                              ? 'Submit Rider Application'
                              : 'Create Customer Account',
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
