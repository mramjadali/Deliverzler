import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/utils/validators.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_text_field.dart';
import 'package:deliverzler/shared/preview/preview_data.dart';
import 'package:flutter/material.dart';

/// Step 1 & Step 2 reusable address details form.
class AddressStepForm extends StatelessWidget {
  const AddressStepForm({
    required this.formKey,
    required this.title,
    required this.addressController,
    required this.contactNameController,
    required this.contactPhoneController,
    required this.onSelectSavedAddress,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final TextEditingController addressController;
  final TextEditingController contactNameController;
  final TextEditingController contactPhoneController;
  final ValueChanged<PreviewAddress> onSelectSavedAddress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: PreviewData.savedAddresses.map((addr) {
              return ActionChip(
                label: Text(addr.label),
                avatar: const Icon(Icons.location_on_outlined, size: 16),
                onPressed: () => onSelectSavedAddress(addr),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Street Address',
            controller: addressController,
            prefixIcon: const Icon(Icons.place_outlined),
            validator: (v) =>
                Validators.requiredField(v, fieldName: 'Street address'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Contact Name',
            controller: contactNameController,
            prefixIcon: const Icon(Icons.person_outline),
            validator: (v) =>
                Validators.requiredField(v, fieldName: 'Contact name'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Contact Phone',
            controller: contactPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: const Icon(Icons.phone_outlined),
            validator: (v) =>
                Validators.requiredField(v, fieldName: 'Contact phone'),
          ),
        ],
      ),
    );
  }
}

/// Step 3: Parcel details form.
class ParcelDetailsStepForm extends StatelessWidget {
  const ParcelDetailsStepForm({
    required this.formKey,
    required this.descriptionController,
    required this.weightController,
    required this.parcelType,
    required this.isFragile,
    required this.onParcelTypeChanged,
    required this.onFragileChanged,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController descriptionController;
  final TextEditingController weightController;
  final String parcelType;
  final bool isFragile;
  final ValueChanged<String> onParcelTypeChanged;
  final ValueChanged<bool> onFragileChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Parcel Details', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: parcelType,
            decoration: const InputDecoration(labelText: 'Parcel Category'),
            items: const [
              DropdownMenuItem(
                value: 'Box / Package',
                child: Text('Box / Package'),
              ),
              DropdownMenuItem(value: 'Documents', child: Text('Documents')),
              DropdownMenuItem(
                value: 'Electronics',
                child: Text('Electronics'),
              ),
              DropdownMenuItem(value: 'Apparel', child: Text('Apparel')),
            ],
            onChanged: (v) {
              if (v != null) onParcelTypeChanged(v);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Parcel Description',
            controller: descriptionController,
            validator: (v) =>
                Validators.requiredField(v, fieldName: 'Description'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Estimated Weight (kg)',
            controller: weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final requiredErr = Validators.requiredField(
                v,
                fieldName: 'Weight',
              );
              if (requiredErr != null) return requiredErr;
              final parsed = double.tryParse(v!.trim());
              if (parsed == null || parsed <= 0) {
                return 'Enter a valid positive weight.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fragile Handling Required'),
            value: isFragile,
            onChanged: onFragileChanged,
          ),
        ],
      ),
    );
  }
}

/// Step 4: Delivery preferences step.
class DeliveryOptionsStep extends StatelessWidget {
  const DeliveryOptionsStep({
    required this.selectedSpeed,
    required this.onSpeedChanged,
    super.key,
  });

  final String selectedSpeed;
  final ValueChanged<String> onSpeedChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const options = [
      (
        'Standard (Next Day)',
        'Best value for scheduled shipments',
        '\$11.00 base',
      ),
      ('Express (Same Day)', 'Delivered within 4–6 hours', '\$18.50 base'),
      ('Priority (2-Hour)', 'Dedicated direct rider dispatch', '\$26.00 base'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delivery Preferences', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        RadioGroup<String>(
          groupValue: selectedSpeed,
          onChanged: (v) {
            if (v != null) onSpeedChanged(v);
          },
          child: Column(
            children: options.map((opt) {
              final (title, subtitle, price) = opt;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => onSpeedChanged(title),
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: title,
                    title: Text(title),
                    subtitle: Text(subtitle),
                    secondary: Text(price, style: theme.textTheme.labelLarge),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
