import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/delivery_provider.dart';
import '../../shared/widgets/jj_app_bar.dart';
import '../../shared/widgets/jj_button.dart';
import '../../shared/widgets/jj_text_field.dart';

class PickupDropoffScreen extends ConsumerStatefulWidget {
  const PickupDropoffScreen({super.key});

  @override
  ConsumerState<PickupDropoffScreen> createState() => _PickupDropoffScreenState();
}

class _PickupDropoffScreenState extends ConsumerState<PickupDropoffScreen> {
  final _pickupCtrl  = TextEditingController();
  final _dropoffCtrl = TextEditingController();
  final _formKey     = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(deliveryDraftProvider);
    _pickupCtrl.text  = draft.pickupAddress;
    _dropoffCtrl.text = draft.dropoffAddress;
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _dropoffCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const JJAppBar(title: 'Pickup & Drop-off'),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Where to & from?',
                  style: GoogleFonts.outfit(
                      fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Enter both addresses clearly for accurate delivery',
                  style: GoogleFonts.outfit(
                      fontSize: 14, color: AppColors.grey)),
              const SizedBox(height: 28),

              // Address route visual
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 14),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 60,
                        color: AppColors.primaryLight.withOpacity(0.4),
                      ),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      children: [
                        JJTextField(
                          label: 'Pickup Address',
                          hint: 'e.g. Osu, Accra',
                          controller: _pickupCtrl,
                          prefix: const Icon(
                              Icons.my_location_rounded,
                              color: AppColors.primaryLight, size: 20),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Enter pickup address' : null,
                        ),
                        const SizedBox(height: 12),
                        JJTextField(
                          label: 'Drop-off Address',
                          hint: 'e.g. Tema Community 1',
                          controller: _dropoffCtrl,
                          prefix: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primaryDark, size: 20),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Enter drop-off address' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.primaryDark, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Be specific — include landmarks or nearby areas to help your rider find you easily.',
                        style: GoogleFonts.outfit(
                            fontSize: 12, color: AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              JJButton(
                label: 'Continue',
                onTap: () {
                  if (!_formKey.currentState!.validate()) return;
                  ref.read(deliveryDraftProvider.notifier).setAddresses(
                        _pickupCtrl.text.trim(),
                        _dropoffCtrl.text.trim(),
                      );
                  context.push('/package-details');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
