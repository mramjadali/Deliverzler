import 'package:deliverzler/core/router/route_paths.dart';
import 'package:deliverzler/core/theme/app_spacing.dart';
import 'package:deliverzler/core/widgets/app_button.dart';
import 'package:deliverzler/core/widgets/app_card.dart';
import 'package:deliverzler/core/widgets/app_preview_banner.dart';
import 'package:deliverzler/core/widgets/app_snackbar.dart';
import 'package:deliverzler/features/authentication/presentation/providers/auth_state_provider.dart';
import 'package:deliverzler/features/delivery/domain/entities/delivery_pricing.dart';
import 'package:deliverzler/features/delivery/domain/repositories/delivery_repository.dart';
import 'package:deliverzler/features/delivery/presentation/providers/delivery_providers.dart';
import 'package:deliverzler/features/delivery/presentation/widgets/create_delivery_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Guided 6-step delivery order creation workflow.
class CreateDeliveryScreen extends ConsumerStatefulWidget {
  const CreateDeliveryScreen({super.key});

  @override
  ConsumerState<CreateDeliveryScreen> createState() =>
      _CreateDeliveryScreenState();
}

class _CreateDeliveryScreenState extends ConsumerState<CreateDeliveryScreen> {
  static const int _totalSteps = 6;
  int _step = 0;

  final _pickupFormKey = GlobalKey<FormState>();
  final _destFormKey = GlobalKey<FormState>();
  final _parcelFormKey = GlobalKey<FormState>();

  final _pickupAddress = TextEditingController();
  final _pickupName = TextEditingController();
  final _pickupPhone = TextEditingController();

  final _destAddress = TextEditingController();
  final _destName = TextEditingController();
  final _destPhone = TextEditingController();

  final _parcelDesc = TextEditingController();
  final _parcelWeight = TextEditingController(text: '1.5');
  String _parcelType = 'Box / Package';
  bool _isFragile = false;
  String _deliverySpeed = 'Express (Same Day)';

  @override
  void dispose() {
    _pickupAddress.dispose();
    _pickupName.dispose();
    _pickupPhone.dispose();
    _destAddress.dispose();
    _destName.dispose();
    _destPhone.dispose();
    _parcelDesc.dispose();
    _parcelWeight.dispose();
    super.dispose();
  }

  DeliveryPriceBreakdown get _priceBreakdown {
    final config =
        ref.read(pricingConfigProvider).value ?? const DeliveryPricingConfig();
    final weight = double.tryParse(_parcelWeight.text.trim()) ?? 1.0;
    return DeliveryPricingEngine.calculateEstimate(
      config: config,
      distanceKm: 5.0,
      weightKg: weight,
      deliverySpeed: _deliverySpeed,
      isFragile: _isFragile,
    );
  }

  double get _estimatedTotal => _priceBreakdown.total;

  Future<void> _nextStep() async {
    final valid = switch (_step) {
      0 => _pickupFormKey.currentState?.validate() ?? false,
      1 => _destFormKey.currentState?.validate() ?? false,
      2 => _parcelFormKey.currentState?.validate() ?? false,
      _ => true,
    };
    if (!valid) return;

    if (_step < _totalSteps - 1) {
      setState(() => _step++);
      return;
    }

    final repo = ref.read(deliveryRepositoryProvider);
    final userId = ref.read(authStateProvider).user?.uid;
    if (repo == null || userId == null) {
      AppSnackbar.show(
        context,
        message:
            'Firebase not configured — order creation requires Phase 4 Firebase setup.',
      );
      context.go(RoutePaths.deliveries);
      return;
    }

    try {
      final breakdown = _priceBreakdown;
      await repo.createDelivery(
        CreateDeliveryInput(
          customerId: userId,
          pickupAddress: _pickupAddress.text.trim(),
          destinationAddress: _destAddress.text.trim(),
          recipientName: _destName.text.trim(),
          recipientPhone: _destPhone.text.trim(),
          parcelDescription: _parcelDesc.text.trim(),
          parcelCategory: _parcelType,
          parcelWeightKg: double.tryParse(_parcelWeight.text.trim()) ?? 1.0,
          deliverySpeed: _deliverySpeed,
          estimatedFee: breakdown.total,
          currency: breakdown.currency,
          paymentMethod: 'cashOnDelivery',
        ),
      );
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Delivery order submitted!',
        type: AppSnackbarType.success,
      );
      context.go(RoutePaths.deliveries);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Unable to create delivery order.',
        type: AppSnackbarType.error,
      );
    }
  }

  void _previousStep() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (_step + 1) / _totalSteps;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Delivery')),
      body: Column(
        children: [
          LinearProgressIndicator(value: progress),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Step ${_step + 1} of $_totalSteps',
                  style: theme.textTheme.labelLarge,
                ),
                Text(_stepTitle(_step), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (_step == 0)
                  AddressStepForm(
                    formKey: _pickupFormKey,
                    title: 'Pickup Details',
                    addressController: _pickupAddress,
                    contactNameController: _pickupName,
                    contactPhoneController: _pickupPhone,
                    onSelectSavedAddress: (addr) {
                      _pickupAddress.text = '${addr.street}, ${addr.city}';
                      _pickupName.text = addr.contactName;
                      _pickupPhone.text = addr.contactPhone;
                    },
                  )
                else if (_step == 1)
                  AddressStepForm(
                    formKey: _destFormKey,
                    title: 'Destination Details',
                    addressController: _destAddress,
                    contactNameController: _destName,
                    contactPhoneController: _destPhone,
                    onSelectSavedAddress: (addr) {
                      _destAddress.text = '${addr.street}, ${addr.city}';
                      _destName.text = addr.contactName;
                      _destPhone.text = addr.contactPhone;
                    },
                  )
                else if (_step == 2)
                  ParcelDetailsStepForm(
                    formKey: _parcelFormKey,
                    descriptionController: _parcelDesc,
                    weightController: _parcelWeight,
                    parcelType: _parcelType,
                    isFragile: _isFragile,
                    onParcelTypeChanged: (v) => setState(() => _parcelType = v),
                    onFragileChanged: (v) => setState(() => _isFragile = v),
                  )
                else if (_step == 3)
                  DeliveryOptionsStep(
                    selectedSpeed: _deliverySpeed,
                    onSpeedChanged: (v) => setState(() => _deliverySpeed = v),
                  )
                else if (_step == 4)
                  _PriceSummaryView(
                    deliverySpeed: _deliverySpeed,
                    weightText: _parcelWeight.text,
                    isFragile: _isFragile,
                    total: _estimatedTotal,
                  )
                else
                  _ConfirmationReviewView(
                    pickup: _pickupAddress.text,
                    destination: _destAddress.text,
                    parcel: '$_parcelType — ${_parcelDesc.text}',
                    speed: _deliverySpeed,
                    total: _estimatedTotal,
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: _step == 0 ? 'Cancel' : 'Back',
                      variant: AppButtonVariant.outlined,
                      onPressed: _previousStep,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: _step == _totalSteps - 1
                          ? 'Confirm Order'
                          : 'Continue',
                      onPressed: _nextStep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _stepTitle(int step) {
    return switch (step) {
      0 => 'Pickup Details',
      1 => 'Destination Details',
      2 => 'Parcel Details',
      3 => 'Delivery Preferences',
      4 => 'Price Summary',
      _ => 'Confirmation',
    };
  }
}

class _PriceSummaryView extends StatelessWidget {
  const _PriceSummaryView({
    required this.deliverySpeed,
    required this.weightText,
    required this.isFragile,
    required this.total,
  });

  final String deliverySpeed;
  final String weightText;
  final bool isFragile;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delivery Price Summary', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              _PriceRow(label: 'Service ($deliverySpeed)', value: 'Included'),
              _PriceRow(
                label: 'Parcel Weight ($weightText kg)',
                value: 'Rate applied',
              ),
              if (isFragile)
                const _PriceRow(label: 'Fragile Handling', value: '+\$3.00'),
              const Divider(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated Total', style: theme.textTheme.titleMedium),
                  Text(
                    '\$${total.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _ConfirmationReviewView extends StatelessWidget {
  const _ConfirmationReviewView({
    required this.pickup,
    required this.destination,
    required this.parcel,
    required this.speed,
    required this.total,
  });

  final String pickup;
  final String destination;
  final String parcel;
  final String speed;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Review & Confirm', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        const AppPreviewBanner(
          message:
              'Order creation & payment gateway integration connect in Phases 5–6.',
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pickup', style: theme.textTheme.labelLarge),
              Text(pickup, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Destination', style: theme.textTheme.labelLarge),
              Text(destination, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Parcel', style: theme.textTheme.labelLarge),
              Text(parcel, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Service', style: theme.textTheme.labelLarge),
              Text(speed, style: theme.textTheme.bodyMedium),
              const Divider(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: theme.textTheme.titleMedium),
                  Text(
                    '\$${total.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
