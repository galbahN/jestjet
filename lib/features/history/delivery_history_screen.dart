import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/models.dart';
import '../../services/delivery_service.dart';
import '../../router/app_router.dart';

// ─────────────────────────────────────────────────────────
// Delivery History Screen
// ─────────────────────────────────────────────────────────
class DeliveryHistoryScreen extends StatefulWidget {
  const DeliveryHistoryScreen({super.key});

  @override
  State<DeliveryHistoryScreen> createState() => _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends State<DeliveryHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _deliveryService = DeliveryService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey400,
          indicatorColor: AppColors.primary,
          labelStyle: AppTextStyles.labelMedium
              .copyWith(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: StreamBuilder<List<DeliveryModel>>(
        stream: _deliveryService.watchClientDeliveries(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data ?? [];
          final active = all
              .where((d) => ['pending', 'assigned', 'picked_up', 'in_transit']
                  .contains(d.status))
              .toList();
          final completed =
              all.where((d) => d.status == 'delivered').toList();
          final cancelled =
              all.where((d) => d.status == 'cancelled').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _DeliveryList(deliveries: active),
              _DeliveryList(deliveries: completed),
              _DeliveryList(deliveries: cancelled),
            ],
          );
        },
      ),
    );
  }
}

class _DeliveryList extends StatelessWidget {
  final List<DeliveryModel> deliveries;
  const _DeliveryList({required this.deliveries});

  @override
  Widget build(BuildContext context) {
    if (deliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 60, color: AppColors.grey300),
            const SizedBox(height: 12),
            Text('No deliveries here', style: AppTextStyles.bodyMedium),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: deliveries.length,
      itemBuilder: (ctx, i) => _HistoryCard(
        delivery: deliveries[i],
        onTap: () =>
            context.push('/history/${deliveries[i].id}'),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final DeliveryModel delivery;
  final VoidCallback onTap;

  const _HistoryCard({required this.delivery, required this.onTap});

  Color get _statusColor => switch (delivery.status) {
        'pending' => AppColors.statusPending,
        'assigned' || 'picked_up' => AppColors.statusActive,
        'in_transit' => AppColors.statusInTransit,
        'delivered' => AppColors.statusDelivered,
        'cancelled' => AppColors.statusCancelled,
        _ => AppColors.grey400,
      };

  String get _statusLabel => switch (delivery.status) {
        'pending' => 'Pending',
        'assigned' => 'Rider Assigned',
        'picked_up' => 'Picked Up',
        'in_transit' => 'In Transit',
        'delivered' => 'Delivered',
        'cancelled' => 'Cancelled',
        _ => delivery.status,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.grey100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    delivery.trackingCode ?? '',
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.primary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(_statusLabel,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: _statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _AddressRow(
              icon: Icons.my_location_rounded,
              color: AppColors.primary,
              text: delivery.pickup.address,
            ),
            const SizedBox(height: 4),
            _AddressRow(
              icon: Icons.location_on_rounded,
              color: AppColors.secondary,
              text: delivery.dropoff.address,
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  timeago.format(delivery.createdAt),
                  style: AppTextStyles.caption,
                ),
                const Spacer(),
                Text(
                  'GHS ${delivery.fee.toStringAsFixed(0)}',
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _AddressRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, size: 10, color: AppColors.white),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: AppTextStyles.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// Delivery Details Screen
// ─────────────────────────────────────────────────────────
class DeliveryDetailsScreen extends StatelessWidget {
  final String deliveryId;

  const DeliveryDetailsScreen({super.key, required this.deliveryId});

  @override
  Widget build(BuildContext context) {
    final service = DeliveryService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: StreamBuilder<DeliveryModel?>(
        stream: service.watchDelivery(deliveryId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data;
          if (d == null) {
            return const Center(child: Text('Delivery not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Status card
                _StatusCard(delivery: d),
                const SizedBox(height: 16),

                // Track button for active
                if (['pending', 'assigned', 'picked_up', 'in_transit']
                    .contains(d.status))
                  ElevatedButton.icon(
                    onPressed: () =>
                        context.push('/tracking/${d.id}'),
                    icon: const Icon(Icons.location_on_rounded, size: 18),
                    label: const Text('Track Live'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                const SizedBox(height: 16),

                _DetailCard(
                  title: 'Route',
                  children: [
                    _InfoRow('From', d.pickup.address),
                    _InfoRow('To', d.dropoff.address),
                    if (d.pickup.landmark?.isNotEmpty == true)
                      _InfoRow('Pickup Landmark', d.pickup.landmark!),
                    if (d.dropoff.landmark?.isNotEmpty == true)
                      _InfoRow('Dropoff Landmark', d.dropoff.landmark!),
                  ],
                ),
                const SizedBox(height: 12),

                _DetailCard(
                  title: 'Package',
                  children: [
                    _InfoRow('Description', d.package.description),
                    _InfoRow('Weight', '${d.package.weightKg} kg'),
                    _InfoRow('Type', d.package.category),
                    if (d.package.isFragile) _InfoRow('Handling', '⚠️ Fragile'),
                  ],
                ),
                const SizedBox(height: 12),

                _DetailCard(
                  title: 'Payment',
                  children: [
                    _InfoRow('Fee', 'GHS ${d.fee.toStringAsFixed(2)}'),
                    _InfoRow('Method', d.paymentMethod),
                    _InfoRow('Status', d.paymentStatus),
                  ],
                ),

                if (d.proofOfDeliveryUrl != null) ...[
                  const SizedBox(height: 12),
                  _DetailCard(
                    title: 'Proof of Delivery',
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          d.proofOfDeliveryUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final DeliveryModel delivery;
  const _StatusCard({required this.delivery});

  Color get _color => switch (delivery.status) {
        'delivered' => AppColors.statusDelivered,
        'cancelled' => AppColors.statusCancelled,
        'in_transit' => AppColors.statusInTransit,
        _ => AppColors.statusActive,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_shipping_rounded,
                color: _color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(delivery.trackingCode ?? '',
                    style: AppTextStyles.caption),
                Text(
                  delivery.status.replaceAll('_', ' ').toUpperCase(),
                  style: AppTextStyles.h4.copyWith(color: _color),
                ),
                Text(delivery.destination,
                    style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 120,
              child: Text(label, style: AppTextStyles.bodySmall)),
          Expanded(
              child: Text(value, style: AppTextStyles.labelMedium)),
        ],
      ),
    );
  }
}
