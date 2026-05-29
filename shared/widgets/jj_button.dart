import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class JJButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final bool outlined;
  final Color? bgColor;
  final Color? textColor;
  final double? width;

  const JJButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.outlined = false,
    this.bgColor,
    this.textColor,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bg = bgColor ?? AppColors.primaryDark;
    final fg = textColor ?? AppColors.white;
    return SizedBox(
      width: width ?? double.infinity,
      height: 54,
      child: outlined
          ? OutlinedButton(
              onPressed: loading ? null : onTap,
              child: _child(AppColors.primaryDark),
            )
          : ElevatedButton(
              onPressed: loading ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _child(fg),
            ),
    );
  }

  Widget _child(Color color) => loading
      ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: AppColors.white))
      : Text(label,
          style: GoogleFonts.outfit(
              fontSize: 16, fontWeight: FontWeight.w600, color: color));
}
