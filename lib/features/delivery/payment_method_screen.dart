import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/delivery_provider.dart';
import '../../shared/widgets/jj_app_bar.dart';
import '../../shared/widgets/jj_button.dart';

class _Method {
  final String id;
  final String name;
  final String subtitle;
  final String emoji;
  final Color color;
  const _Method(this.id, this.name, this.subtitle, this.emoji, this.color);
}

const _methods = [
  _Method(AppConstants.payMomo, 'MTN Mobile Money', 'Pay with MoMo', '🟡', Color(0xFFFFB300)),
  _Method(AppConstants.payTelecel, 'Telecel Cash', 'Pay with Telecel', '🔴', Color(0xFFE53935)),
  _Method(AppConstants.payCard, 'Debit / Credit Card', 'Visa, Mastercard', '💳', Color(0xFF1565C0)),
  _Method(AppConstants.payCash, 'Cash on Delivery', 'Pay when received', '💵', AppColors.success),
];

class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  ConsumerState<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(deliveryDraftProvider).paymentMethod;
    if (_selected!.isEmpty) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const JJAppBar(title: 'Payment Method'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How would you like to pay?',
                style: GoogleFonts.outfit(
                    fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Select your preferred payment method',
                style: GoogleFonts.outfit(fontSize: 14, color: AppColors.grey)),
            const SizedBox(height: 28),
            ...(_methods.map((m) => _MethodTile(
                  method: m,
                  selected: _selected == m.id,
                  onTap: () => setState(() => _selected = m.id),
                ))),
            const Spacer(),
            JJButton(
              label: 'Continue',
              onTap: _selected == null
                  ? null
                  : () {
                      ref
                          .read(deliveryDraftProvider.notifier)
                          .setPaymentMethod(_selected!);
                      context.push('/order-summary');
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final _Method method;
  final bool selected;
  final VoidCallback onTap;
  const _MethodTile(
      {required this.method, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? method.color.withOpacity(0.07)
              : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? method.color : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(method.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.name,
                      style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black)),
                  Text(method.subtitle,
                      style: GoogleFonts.outfit(
                          fontSize: 12, color: AppColors.grey)),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? method.color : AppColors.greyLight,
            ),
          ],
        ),
      ),
    );
  }
}
