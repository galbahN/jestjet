import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/jj_button.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/delivery_service.dart';
import '../../router/app_router.dart';

class OrderSummaryScreen extends StatefulWidget {
  final DeliveryModel delivery;

  const OrderSummaryScreen({super.key, required this.delivery});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  bool _isPlacing = false;
  final _deliveryService = DeliveryService();

  Future<void> _placeOrder() async {
    setState(() => _isPlacing = true);
    try {
      final created =
          await _deliveryService.createDelivery(widget.delivery);
      if (!mounted) return;
      // Show success dialog
      await _showSuccessDialog(created);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacing = false);
    }
  }

  Future<void> _showSuccessDialog(DeliveryModel delivery) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primarySurface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.primary, size: 48),
              ),
              const SizedBox(height: 20),
              Text('Order Placed!', style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text(
                'Your delivery request has been submitted. A rider will be assigned shortly.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.grey50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.qr_code_2_rounded,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      delivery.trackingCode ?? '',
                      style: AppTextStyles.h4
                          .copyWith(color: AppColors.primary, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              JJButton(
                label: 'Track Order',
                onPressed: () {
                  Navigator.pop(context);
                  context.go('/tracking/${delivery.id}');
                },
              ),
              const SizedBox(height: 10),
              JJButton(
                label: 'Back to Home',
                variant: ButtonVariant.outline,
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.home);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.delivery;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Summary'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Route summary
                    _SummaryCard(
                      title: 'Delivery Route',
                      child: Column(
                        children: [
                          _AddressRow(
                            icon: Icons.my_location_rounded,
                            color: AppColors.primary,
                            label: 'Pickup',
                            address: d.pickup.address,
                            landmark: d.pickup.landmark,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 11),
                            child: Container(
                              width: 2,
                              height: 28,
                              color: AppColors.grey200,
                            ),
                          ),
                          _AddressRow(
                            icon: Icons.location_on_rounded,
                            color: AppColors.secondary,
                            label: 'Drop-off',
                            address: d.dropoff.address,
                            landmark: d.dropoff.landmark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Package
                    _SummaryCard(
                      title: 'Package',
                      child: Column(
                        children: [
                          _InfoRow('Description', d.package.description),
                          _InfoRow('Weight', '${d.package.weightKg} kg'),
                          _InfoRow('Category', _capitalize(d.package.category)),
                          if (d.package.isFragile)
                            _InfoRow('Note', '⚠️ Fragile item'),
                          if (d.package.specialInstructions?.isNotEmpty ==
                              true)
                            _InfoRow('Instructions',
                                d.package.specialInstructions!),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Payment
                    _SummaryCard(
                      title: 'Payment',
                      child: Column(
                        children: [
                          _InfoRow('Method', _paymentLabel(d.paymentMethod)),
                          _InfoRow('Destination', d.destination),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Delivery Fee',
                                  style: AppTextStyles.h4),
                              Text(
                                'GHS ${d.fee.toStringAsFixed(2)}',
                                style: AppTextStyles.h3.copyWith(
                                    color: AppColors.primary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Estimated time
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentDark),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              color: AppColors.primaryDark, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.primaryDark),
                                children: [
                                  const TextSpan(
                                      text: 'Estimated delivery: '),
                                  TextSpan(
                                    text: d.destination.contains('Kumasi')
                                        ? '24 – 72 hours'
                                        : 'Same day or next day',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.grey100)),
              ),
              child: JJButton(
                label: 'Place Order',
                isLoading: _isPlacing,
                onPressed: _placeOrder,
                prefixIcon: const Icon(Icons.rocket_launch_rounded,
                    size: 18, color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _paymentLabel(String method) => switch (method) {
        'mobile_money' => 'Mobile Money',
        'card' => 'Debit / Credit Card',
        'cash' => 'Cash on Pickup',
        _ => method,
      };
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SummaryCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h4),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String address;
  final String? landmark;

  const _AddressRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.address,
    this.landmark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, size: 12, color: AppColors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              Text(address, style: AppTextStyles.labelLarge),
              if (landmark?.isNotEmpty == true)
                Text(landmark!, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.labelMedium),
          ),
        ],
      ),
    );
  }
}
