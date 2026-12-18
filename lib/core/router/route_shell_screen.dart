import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Clean Phase 2 route shell for modules pending upcoming implementation phases.
class RouteShellScreen extends StatelessWidget {
  const RouteShellScreen({
    required this.title,
    required this.phaseLabel,
    required this.description,
    super.key,
  });

  final String title;
  final String phaseLabel;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.splash),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(label: Text(phaseLabel)),
                  const SizedBox(height: AppSpacing.md),
                  Text(title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Return to Splash',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => context.go(RoutePaths.splash),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
