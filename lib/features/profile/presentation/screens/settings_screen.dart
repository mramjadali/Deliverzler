import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/shared/models/user_role.dart';
import 'package:deliverzler/shared/providers/active_role_provider.dart';
import 'package:deliverzler/shared/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Application settings screen with theme switcher and Phase 3 role preview switcher.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final activeRole = ref.watch(activeRoleProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (set) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(set.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Role Workspace Preview (Phase 3)',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Switch between Customer, Rider, and Admin UI flows.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: UserRole.values.map((role) {
                    return ChoiceChip(
                      label: Text(role.displayName),
                      selected: activeRole == role,
                      onSelected: (_) {
                        ref.read(activeRoleProvider.notifier).setRole(role);
                        switch (role) {
                          case UserRole.customer:
                            context.go(RoutePaths.home);
                          case UserRole.rider:
                            context.go(RoutePaths.riderDashboard);
                          case UserRole.admin:
                            context.go(RoutePaths.admin);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () => context.push(RoutePaths.support),
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.support_agent_outlined),
              title: Text('Help & Support'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
    );
  }
}
