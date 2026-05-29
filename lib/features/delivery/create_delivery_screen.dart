import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/delivery_provider.dart';
import '../../shared/widgets/jj_app_bar.dart';
import '../../shared/widgets/jj_button.dart';

class CreateDeliveryScreen extends ConsumerWidget {
  const CreateDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(deliveryDraftProvider);

    void selectRoute(String route) {
      ref.read(deliveryDraftProvider.notifier).setRoute(route);
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const JJAppBar(title: 'Send a Package'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Where is it going?',
                style: GoogleFonts.outfit(
                    fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Select your delivery route',
                style: GoogleFonts.outfit(fontSize: 14, color: AppColors.grey)),
            const SizedBox(height: 28),
            _RouteCard(
              selected: draft.route == AppConstants.routeAccra,
              onTap: () => selectRoute(AppConstants.routeAccra),
              icon: Icons.location_city_rounded,
              title: 'Within Accra',
              priceRange: 'GH₵ 40 – 50',
              time: 'Same day / Next day',
              color: AppColors.primaryDark,
            ),
            const SizedBox(height: 16),
            _RouteCard(
              selected: draft.route == AppConstants.routeKumasi,
              onTap: () => selectRoute(AppConstants.routeKumasi),
              icon: Icons.local_shipping_rounded,
              title: 'Accra → Kumasi',
              priceRange: 'GH₵ 45 (fixed)',
              time: '24 – 72 hours · Max 10kg',
              color: const Color(0xFF4A7050),
              badge: 'Portable packages only',
            ),
            const Spacer(),
            JJButton(
              label: 'Continue',
              onTap: draft.isRouteSelected
                  ? () => context.push('/pickup-dropoff')
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String priceRange;
  final String time;
  final Color color;
  final String? badge;

  const _RouteCard({
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.title,
    required this.priceRange,
    required this.time,
    required this.color,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.08) : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : AppColors.divider,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black)),
                  const SizedBox(height: 2),
                  Text(priceRange,
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: color)),
                  Text(time,
                      style: GoogleFonts.outfit(
                          fontSize: 12, color: AppColors.grey)),
                  if (badge != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(badge!,
                          style: GoogleFonts.outfit(
                              fontSize: 10,
                              color: AppColors.black,
                              fontWeight: FontWeight.w500)),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? color : AppColors.greyLight,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
