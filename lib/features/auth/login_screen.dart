import '../../router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../core/widgets/jj_button.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/jj_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  String get _fullPhone => '+233${_phoneController.text.trim()}';

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    await _authService.sendOtp(
      phoneNumber: _fullPhone,
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        if (mounted) context.go(AppRoutes.home);
      },
      verificationFailed: (e) {
        setState(() => _isLoading = false);
        _showError(e.message ?? 'Verification failed');
      },
      codeSent: (verificationId, resendToken) {
        setState(() => _isLoading = false);
        context.push(AppRoutes.otp, extra: {
          'phone': _fullPhone,
          'verificationId': verificationId,
          'isNewUser': false,
        });
      },
      codeAutoRetrievalTimeout: (_) {
        setState(() => _isLoading = false);
      },
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Header
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 24),
                Text('Welcome back!', style: AppTextStyles.h1),
                const SizedBox(height: 8),
                Text(
                  'Enter your phone number to continue',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 40),

                // Phone Input
                Text('Phone Number', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _sendOtp(),
                  decoration: InputDecoration(
                    prefixIcon: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🇬🇭', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 6),
                          Text('+233',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.grey700)),
                          const SizedBox(width: 6),
                          Container(
                            width: 1,
                            height: 20,
                            color: AppColors.grey300,
                          ),
                        ],
                      ),
                    ),
                    hintText: '0XX XXX XXXX',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your phone number';
                    if (v.length < 9) return 'Enter a valid Ghanaian number';
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                JJButton(
                  label: 'Send OTP',
                  isLoading: _isLoading,
                  onPressed: _sendOtp,
                  suffixIcon: const Icon(Icons.arrow_forward_rounded,
                      size: 18, color: AppColors.white),
                ),
                const SizedBox(height: 24),

                // Sign up link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? ",
                        style: AppTextStyles.bodyMedium),
                    TextButton(
                      onPressed: () => context.push(AppRoutes.signup),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Sign up',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Pricing info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppColors.accent, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: AppColors.primaryDark),
                          const SizedBox(width: 6),
                          Text('Delivery Rates',
                              style: AppTextStyles.labelLarge
                                  .copyWith(color: AppColors.primaryDark)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _rateRow('📍 Within Accra', 'GHS 40 – 50'),
                      const SizedBox(height: 4),
                      _rateRow('🚀 Accra → Kumasi', 'GHS 45 (≤10kg)'),
                      const SizedBox(height: 4),
                      _rateRow('⏱ Delivery time', '24 – 72 hours'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rateRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(value,
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryDark)),
        ],
      );
}