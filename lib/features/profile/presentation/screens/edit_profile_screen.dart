import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/utils/validators.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Edit profile screen updating permitted personal fields only.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authStateProvider).user;
    _nameController = TextEditingController(
      text: user?.fullName ?? PreviewData.customerName,
    );
    _phoneController = TextEditingController(
      text: user?.phoneNumber ?? '+1 (555) 234-8910',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final failure = await ref
        .read(authStateProvider.notifier)
        .updateProfile(
          fullName: _nameController.text,
          phoneNumber: _phoneController.text,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (failure != null) {
      AppSnackbar.show(
        context,
        message: failure.message,
        type: AppSnackbarType.error,
      );
    } else {
      AppSnackbar.show(
        context,
        message: 'Profile updated successfully.',
        type: AppSnackbarType.success,
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Full Name',
                    controller: _nameController,
                    enabled: !_isSaving,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'Full name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Phone Number',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    enabled: !_isSaving,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'Phone number'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Save Changes',
                    isLoading: _isSaving,
                    onPressed: _save,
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
