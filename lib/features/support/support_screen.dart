import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.support_agent_rounded,
                        color: AppColors.accent, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'We\'re here to help',
                      style: AppTextStyles.h2
                          .copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Reach out through any of the channels below',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              Text('Contact Us', style: AppTextStyles.h3),
              const SizedBox(height: 16),

              _ContactCard(
                icon: Icons.phone_rounded,
                color: AppColors.success,
                title: 'Call Us',
                subtitle: AppConstants.supportPhone,
                onTap: () => _launch('tel:${AppConstants.supportPhone}'),
              ),
              const SizedBox(height: 12),
              _ContactCard(
                icon: Icons.chat_rounded,
                color: const Color(0xFF25D366),
                title: 'WhatsApp',
                subtitle: 'Chat with us on WhatsApp',
                onTap: () => _launch(
                    'https://wa.me/${AppConstants.supportWhatsApp.replaceAll('+', '')}'),
              ),
              const SizedBox(height: 12),
              _ContactCard(
                icon: Icons.email_rounded,
                color: AppColors.info,
                title: 'Email',
                subtitle: AppConstants.supportEmail,
                onTap: () =>
                    _launch('mailto:${AppConstants.supportEmail}'),
              ),
              const SizedBox(height: 28),

              Text('FAQs', style: AppTextStyles.h3),
              const SizedBox(height: 16),

              ..._faqs.map((faq) => _FaqItem(
                    question: faq['q']!,
                    answer: faq['a']!,
                  )),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static const _faqs = [
    {
      'q': 'How long does delivery take?',
      'a':
          'Within Accra: same day or next day. Accra to Kumasi: 24–72 hours after pickup.',
    },
    {
      'q': 'How much does a delivery cost?',
      'a':
          'Within Accra: GHS 40–50. Accra to Kumasi: fixed GHS 45 for packages not exceeding 10kg.',
    },
    {
      'q': 'Can I track my package?',
      'a':
          'Yes! Once a rider is assigned, you can track your package live on the map from the app.',
    },
    {
      'q': 'What payment methods do you accept?',
      'a':
          'We accept MTN Mobile Money, Telecel Cash, Debit/Credit Card via Paystack, and Cash on Pickup.',
    },
    {
      'q': 'Can I cancel a delivery?',
      'a':
          'Yes, you can cancel a pending delivery before a rider is assigned. Go to your delivery details to cancel.',
    },
  ];
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.grey100),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelLarge),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.grey400),
          ],
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _expanded ? AppColors.secondary : AppColors.grey100,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(widget.question, style: AppTextStyles.labelLarge),
          trailing: Icon(
            _expanded ? Icons.remove_rounded : Icons.add_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          onExpansionChanged: (v) => setState(() => _expanded = v),
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(widget.answer, style: AppTextStyles.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
