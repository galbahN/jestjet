import 'dart:async';
import '../../models/models.dart';
import '../../router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../core/widgets/jj_button.dart';
import '../../core/theme/app_text_styles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String verificationId;
  final bool isNewUser;
  final Map<String, dynamic>? userData;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    this.isNewUser = false,
    this.userData,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _authService = AuthService();
  String _otp = '';
  bool _isLoading = false;
  bool _hasError = false;
  int _resendSeconds = 60;
  Timer? _timer;
  late String _verificationId;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds <= 0) {
        t.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _verify() async {
    if (_otp.length < 6) {
      setState(() => _hasError = true);
      return;
    }
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final cred = await _authService.verifyOtp(
        verificationId: _verificationId,
        smsCode: _otp,
      );

      if (widget.isNewUser && widget.userData != null && cred.user != null) {
        final user = UserModel(
          uid: cred.user!.uid,
          fullName: widget.userData!['fullName'],
          phone: widget.userData!['phone'],
          email: widget.userData!['email'],
          role: 'client',
          createdAt: DateTime.now(),
        );
        await _authService.saveUserProfile(user);
      }

      if (mounted) context.go(AppRoutes.home);
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      _showError(e.message ?? 'Invalid OTP. Please try again.');
    }
  }

  Future<void> _resend() async {
    await _authService.sendOtp(
      phoneNumber: widget.phoneNumber,
      verificationCompleted: (cred) async {
        await FirebaseAuth.instance.signInWithCredential(cred);
        if (mounted) context.go(AppRoutes.home);
      },
      verificationFailed: (e) => _showError(e.message ?? 'Failed'),
      codeSent: (id, _) {
        setState(() => _verificationId = id);
        _startTimer();
        _showSuccess('OTP resent successfully');
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Phone'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.sms_outlined,
                    color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 24),
              Text('Enter OTP', style: AppTextStyles.h1),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyMedium,
                  children: [
                    const TextSpan(text: 'We sent a 6-digit code to '),
                    TextSpan(
                      text: widget.phoneNumber,
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              PinCodeTextField(
                appContext: context,
                length: 6,
                onChanged: (v) => setState(() {
                  _otp = v;
                  _hasError = false;
                }),
                onCompleted: (_) => _verify(),
                keyboardType: TextInputType.number,
                animationType: AnimationType.scale,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: 54,
                  fieldWidth: 46,
                  activeFillColor: AppColors.white,
                  selectedFillColor: AppColors.primarySurface,
                  inactiveFillColor: AppColors.grey50,
                  activeColor: AppColors.primary,
                  selectedColor: AppColors.primary,
                  inactiveColor: AppColors.grey200,
                  errorBorderColor: AppColors.error,
                ),
                enableActiveFill: true,
                hasError: _hasError,
                errorTextSpace: 20,
              ),
              if (_hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Invalid code. Please check and try again.',
                    style:
                        AppTextStyles.caption.copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: 32),

              JJButton(
                label: 'Verify',
                isLoading: _isLoading,
                onPressed: _verify,
              ),
              const SizedBox(height: 24),

              Center(
                child: _resendSeconds > 0
                    ? Text(
                        'Resend code in ${_resendSeconds}s',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.grey500),
                      )
                    : TextButton(
                        onPressed: _resend,
                        child: Text(
                          'Resend OTP',
                          style: AppTextStyles.labelLarge
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}