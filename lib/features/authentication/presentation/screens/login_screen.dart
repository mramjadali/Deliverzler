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
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:deliverzler/shared/providers/active_role_provider.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Unified login screen connected to [authStateProvider].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.initialRole, super.key});

  final UserRole? initialRole;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  late UserRole _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole ?? UserRole.customer;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final config = ref.read(appConfigProvider);
    if (!config.isFirebaseConfigured) {
      // Explicit development-only preview mode when Firebase is not configured.
      ref.read(activeRoleProvider.notifier).setRole(_selectedRole);
      AppSnackbar.show(
        context,
        message:
            'Firebase not configured — entering ${_selectedRole.displayName} UI preview.',
      );
      switch (_selectedRole) {
        case UserRole.customer:
          context.go(RoutePaths.home);
        case UserRole.rider:
          context.go(RoutePaths.riderDashboard);
        case UserRole.admin:
          context.go(RoutePaths.admin);
      }
      return;
    }

    final failure = await ref
        .read(authStateProvider.notifier)
        .signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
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

  Future<void> _signInWithGoogle() async {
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
        .signInWithGoogle();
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
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.splash),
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
                        'Firebase not configured — running in UI preview mode. See FIREBASE_SETUP.md.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text('Welcome back', style: theme.textTheme.headlineLarge),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Sign in to manage deliveries with Deliverzler.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (!config.isFirebaseConfigured) ...[
                  SegmentedButton<UserRole>(
                    segments: const [
                      ButtonSegment(
                        value: UserRole.customer,
                        label: Text('Customer'),
                        icon: Icon(Icons.person_outline),
                      ),
                      ButtonSegment(
                        value: UserRole.rider,
                        label: Text('Rider'),
                        icon: Icon(Icons.delivery_dining_outlined),
                      ),
                      ButtonSegment(
                        value: UserRole.admin,
                        label: Text('Admin'),
                        icon: Icon(Icons.admin_panel_settings_outlined),
                      ),
                    ],
                    selected: {_selectedRole},
                    onSelectionChanged: (set) {
                      setState(() => _selectedRole = set.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Email Address',
                          hint: 'name@example.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Icon(Icons.email_outlined),
                          validator: Validators.email,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Password',
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          prefixIcon: const Icon(Icons.lock_outline),
                          enabled: !isLoading,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                          validator: Validators.password,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: isLoading
                                ? null
                                : () => context.go(RoutePaths.forgotPassword),
                            child: const Text('Forgot Password?'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppButton(
                          label: config.isFirebaseConfigured
                              ? 'Sign In'
                              : 'Sign In as ${_selectedRole.displayName}',
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                        if (config.isFirebaseConfigured ||
                            _selectedRole == UserRole.customer) ...[
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(
                            label: 'Continue with Google',
                            variant: AppButtonVariant.outlined,
                            icon: Icons.g_mobiledata_rounded,
                            onPressed: isLoading ? null : _signInWithGoogle,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'New to Deliverzler?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () => context.go(RoutePaths.register),
                      child: const Text('Create Account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
