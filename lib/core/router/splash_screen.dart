import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_colors.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/features/authentication/domain/entities/auth_state.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/shared/providers/app_config_provider.dart';
import 'package:deliverzler/shared/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Phase 2 foundation splash & environment status screen.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final authState = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deliverzler'),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Icon(
                            Icons.local_shipping_outlined,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deliverzler',
                                style: theme.textTheme.headlineMedium,
                              ),
                              Text(
                                'E-Commerce Delivery Management Platform',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    const SizedBox(height: AppSpacing.sm),
                    _StatusRow(
                      label: 'Environment',
                      value: config.environment.name.toUpperCase(),
                      isReady: true,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _StatusRow(
                      label: 'Firebase',
                      value: config.isFirebaseConfigured
                          ? 'Configured'
                          : 'Not configured (see FIREBASE_SETUP.md)',
                      isReady: config.isFirebaseConfigured,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _StatusRow(
                      label: 'Google Maps',
                      value: config.isMapsConfigured
                          ? 'Configured'
                          : 'Not configured (see GOOGLE_MAPS_SETUP.md)',
                      isReady: config.isMapsConfigured,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _StatusRow(
                      label: 'Auth State',
                      value: authState.status == AuthStatus.unconfigured
                          ? 'Pending Firebase setup'
                          : authState.status.name,
                      isReady: authState.isAuthenticated,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Phase 3 UI Preview Entry',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Customer Workspace',
              icon: Icons.home_outlined,
              onPressed: () => context.go(RoutePaths.home),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Rider Workspace',
              variant: AppButtonVariant.secondary,
              icon: Icons.delivery_dining_outlined,
              onPressed: () => context.go(RoutePaths.riderDashboard),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Admin Workspace',
              variant: AppButtonVariant.outlined,
              icon: Icons.admin_panel_settings_outlined,
              onPressed: () => context.go(RoutePaths.admin),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Onboarding',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => context.go(RoutePaths.onboarding),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Sign In',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => context.go(RoutePaths.login),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.isReady,
  });

  final String label;
  final String value;
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isReady ? Icons.check_circle_outline : Icons.info_outline,
          size: 18,
          color: isReady ? AppColors.success : AppColors.warning,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text('$label: ', style: theme.textTheme.labelLarge),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}
