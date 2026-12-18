import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/utils/validators.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Customer & rider help/support screen.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Frequently Asked Questions',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                const ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('How is delivery pricing calculated?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        'Pricing combines base pickup fee, distance rate, parcel weight tier, and delivery speed option.',
                      ),
                    ),
                  ],
                ),
                const ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('How do I track my parcel?'),
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        'Open the Track tab or tap an active order to view live GPS location and delivery milestones.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contact Support', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Subject',
                    controller: _subjectController,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'Subject'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Message',
                    controller: _messageController,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'Message'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Submit Ticket',
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      AppSnackbar.show(
                        context,
                        message:
                            'Support ticket submission connects to Firebase in Phase 6.',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
