import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/delivery_provider.dart';
import '../../shared/widgets/jj_app_bar.dart';
import '../../shared/widgets/jj_button.dart';
import '../../shared/widgets/jj_text_field.dart';

class PackageDetailsScreen extends ConsumerStatefulWidget {
  const PackageDetailsScreen({super.key});

  @override
  ConsumerState<PackageDetailsScreen> createState() => _PackageDetailsScreenState();
}

class _PackageDetailsScreenState extends ConsumerState<PackageDetailsScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _descCtrl  = TextEditingController();
  final _weightCtrl = TextEditingController();
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(deliveryDraftProvider);
    _selectedType  = draft.packageType.isEmpty ? null : draft.packageType;
    _weightCtrl.text = draft.weight > 0 ? draft.weight.toString() : '';
    _descCtrl.text   = draft.description;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(deliveryDraftProvider);
    final isKumasi = draft.route == AppConstants.routeKumasi;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const JJAppBar(title: 'Package Details'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tell us about your package',
                  style: GoogleFonts.outfit(
                      fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Accurate details ensure safe handling',
                  style: GoogleFonts.outfit(
                      fontSize: 14, color: AppColors.grey)),
              const SizedBox(height: 28),

              // Package type
              Text('Package Type',
                  style: GoogleFonts.outfit(
                      fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.packageTypes
                    .map((t) => GestureDetector(
                          onTap: () => setState(() => _selectedType = t),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedType == t
                                  ? AppColors.primaryDark
                                  : AppColors.inputFill,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(t,
                                style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: _selectedType == t
                                        ? AppColors.white
                                        : AppColors.black,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ))
                    .toList(),
              ),
              if (_selectedType == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Please select a package type',
                      style: GoogleFonts.outfit(
                          fontSize: 12, color: AppColors.error)),
                ),
              const SizedBox(height: 20),

              JJTextField(
                label: 'Weight (kg)',
                hint: isKumasi ? 'Max 10 kg' : 'Estimated weight',
                controller: _weightCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefix: const Icon(Icons.scale_outlined,
                    color: AppColors.grey, size: 20),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter package weight';
                  final w = double.tryParse(v);
                  if (w == null || w <= 0) return 'Enter a valid weight';
                  if (isKumasi && w > AppConstants.kumasiMaxWeight)
                    return 'Max ${AppConstants.kumasiMaxWeight}kg for Kumasi';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              JJTextField(
                label: 'Description',
                hint: 'Briefly describe your package contents',
                controller: _descCtrl,
                maxLines: 3,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Add a brief description' : null,
              ),
              const SizedBox(height: 20),

              if (isKumasi)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.warning.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.warning, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kumasi deliveries must not exceed 10kg. Fragile items should be well packaged.',
                          style: GoogleFonts.outfit(
                              fontSize: 12, color: AppColors.black),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 28),

              JJButton(
                label: 'Continue',
                onTap: () {
                  if (!_formKey.currentState!.validate()) return;
                  if (_selectedType == null) return;
                  ref.read(deliveryDraftProvider.notifier).setPackageDetails(
                        type: _selectedType!,
                        weight: double.parse(_weightCtrl.text),
                        description: _descCtrl.text.trim(),
                      );
                  context.push('/payment');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
