import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/jj_button.dart';
import '../../core/constants/app_constants.dart';
import '../../router/app_router.dart';
import 'create_delivery_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selected = AppConstants.paymentMobileMoney;
  String _momoProvider = 'mtn'; // 'mtn' | 'telecel'
  final _momoNumberCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _methods = const [
    _PayMethod(
      value: AppConstants.paymentMobileMoney,
      label: 'Mobile Money',
      subtitle: 'MTN MoMo or Telecel Cash',
      icon: Icons.phone_android_rounded,
      color: Color(0xFFFFCC00),
    ),
    _PayMethod(
      value: AppConstants.paymentCard,
      label: 'Debit / Credit Card',
      subtitle: 'Visa, Mastercard via Paystack',
      icon: Icons.credit_card_rounded,
      color: Color(0xFF1A56DB),
    ),
    _PayMethod(
      value: AppConstants.paymentCash,
      label: 'Cash on Pickup',
      subtitle: 'Pay rider when package is collected',
      icon: Icons.payments_outlined,
      color: AppColors.success,
    ),
  ];

  @override
  void dispose() {
    _momoNumberCtrl.dispose();
    super.dispose();
  }

  void _continue() {
    if (_selected == AppConstants.paymentMobileMoney) {
      if (!_formKey.currentState!.validate()) return;
    }
    context.push(AppRoutes.orderSummary, extra: {
      'paymentMethod': _selected,
      'momoProvider': _momoProvider,
      'momoNumber': _momoNumberCtrl.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Method'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StepProgress(current: 4, total: 4),
                const SizedBox(height: 28),
                Text('How would you like to pay?', style: AppTextStyles.h2),
                const SizedBox(height: 6),
                Text('Secure payment powered by Paystack',
                    style: AppTextStyles.bodyMedium),
                const SizedBox(height: 28),

                ..._methods.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PayMethodCard(
                    method: m,
                    isSelected: _selected == m.value,
                    onTap: () => setState(() => _selected = m.value),
                  ),
                )),

                // MoMo details
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  child: _selected == AppConstants.paymentMobileMoney
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text('Mobile Money Details',
                                style: AppTextStyles.labelLarge),
                            const SizedBox(height: 12),

                            // Provider toggle
                            Row(
                              children: [
                                _ProviderChip(
                                  label: 'MTN MoMo',
                                  emoji: '🟡',
                                  isSelected: _momoProvider == 'mtn',
                                  onTap: () =>
                                      setState(() => _momoProvider = 'mtn'),
                                ),
                                const SizedBox(width: 10),
                                _ProviderChip(
                                  label: 'Telecel Cash',
                                  emoji: '🔴',
                                  isSelected: _momoProvider == 'telecel',
                                  onTap: () => setState(
                                      () => _momoProvider = 'telecel'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            TextFormField(
                              controller: _momoNumberCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                hintText: '0XX XXX XXXX',
                                prefixIcon: Icon(Icons.phone_outlined,
                                    color: AppColors.grey400),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Enter your MoMo number';
                                }
                                if (v.length < 10) return 'Invalid number';
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 16),

                // Security note
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded,
                          size: 16, color: AppColors.success),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your payment is encrypted and secure. We never store card details.',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.grey600),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                JJButton(
                  label: 'Review Order',
                  onPressed: _continue,
                  suffixIcon: const Icon(Icons.arrow_forward_rounded,
                      size: 18, color: AppColors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayMethod {
  final String value;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _PayMethod({
    required this.value,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _PayMethodCard extends StatelessWidget {
  final _PayMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PayMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.grey200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: method.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(method.icon, color: method.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.label, style: AppTextStyles.labelLarge),
                  Text(method.subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color:
                      isSelected ? AppColors.primary : AppColors.grey300,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: AppColors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProviderChip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.grey200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.grey700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
