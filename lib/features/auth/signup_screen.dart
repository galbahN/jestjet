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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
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
      codeSent: (verificationId, _) {
        setState(() => _isLoading = false);
        context.push(AppRoutes.otp, extra: {
          'phone': _fullPhone,
          'verificationId': verificationId,
          'isNewUser': true,
          'userData': {
            'fullName': _nameController.text.trim(),
            'phone': _fullPhone,
            'email': _emailController.text.trim(),
          },
        });
      },
      codeAutoRetrievalTimeout: (_) => setState(() => _isLoading = false),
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
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join JestJet 🚀', style: AppTextStyles.h2),
                const SizedBox(height: 6),
                Text(
                  'Create your account and start sending packages today',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 32),

                JJTextField(
                  label: 'Full Name',
                  hint: 'e.g. Kofi Mensah',
                  controller: _nameController,
                  prefixIcon: const Icon(Icons.person_outline_rounded,
                      color: AppColors.grey400),
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter your full name';
                    if (v.trim().split(' ').length < 2) {
                      return 'Enter first and last name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Phone
                Text('Phone Number', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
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
                              width: 1, height: 20, color: AppColors.grey300),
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
                const SizedBox(height: 20),

                JJTextField(
                  label: 'Email (Optional)',
                  hint: 'you@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined,
                      color: AppColors.grey400),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _sendOtp(),
                  validator: (v) {
                    if (v != null && v.isNotEmpty) {
                      if (!v.contains('@')) return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                JJButton(
                  label: 'Continue',
                  isLoading: _isLoading,
                  onPressed: _sendOtp,
                  suffixIcon: const Icon(Icons.arrow_forward_rounded,
                      size: 18, color: AppColors.white),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account? ',
                        style: AppTextStyles.bodyMedium),
                    TextButton(
                      onPressed: () => context.pop(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Log in',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}