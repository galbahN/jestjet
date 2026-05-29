import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../models/models.dart';
import '../../services/delivery_service.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String deliveryId;

  const LiveTrackingScreen({super.key, required this.deliveryId});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  GoogleMapController? _mapController;
  final _deliveryService = DeliveryService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<DeliveryModel?>(
        stream: _deliveryService.watchDelivery(widget.deliveryId),
        builder: (context, snap) {
          final delivery = snap.data;

          return Stack(
            children: [
              // Map
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(AppConstants.accraLat, AppConstants.accraLng),
                  zoom: AppConstants.defaultZoom,
                ),
                onMapCreated: (c) => _mapController = c,
                markers: _buildMarkers(delivery),
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),

              // Back button
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_ios_rounded,
                          size: 18, color: AppColors.grey800),
                    ),
                  ),
                ),
              ),

              // Bottom panel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x15000000),
                        blurRadius: 20,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.grey200,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (delivery == null)
                        const Center(child: CircularProgressIndicator())
                      else ...[
                        Row(
                          children: [
                            _StatusBadge(status: delivery.status),
                            const Spacer(),
                            Text(
                              delivery.trackingCode ?? '',
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Steps
                        _TrackingSteps(status: delivery.status),
                        const SizedBox(height: 20),

                        // Rider info if assigned
                        if (delivery.riderName != null)
                          _RiderCard(
                            riderName: delivery.riderName!,
                            deliveryId: delivery.id,
                          ),

                        // Addresses
                        const SizedBox(height: 12),
                        _MiniAddressRow(
                          icon: Icons.my_location_rounded,
                          color: AppColors.primary,
                          text: delivery.pickup.address,
                        ),
                        Container(
                          width: 2,
                          height: 16,
                          margin: const EdgeInsets.only(left: 11),
                          color: AppColors.grey200,
                        ),
                        _MiniAddressRow(
                          icon: Icons.location_on_rounded,
                          color: AppColors.secondary,
                          text: delivery.dropoff.address,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Set<Marker> _buildMarkers(DeliveryModel? delivery) {
    final markers = <Marker>{};
    if (delivery == null) return markers;

    markers.add(Marker(
      markerId: const MarkerId('pickup'),
      position: LatLng(
          delivery.pickup.latitude, delivery.pickup.longitude),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(title: 'Pickup', snippet: delivery.pickup.address),
    ));

    markers.add(Marker(
      markerId: const MarkerId('dropoff'),
      position: LatLng(
          delivery.dropoff.latitude, delivery.dropoff.longitude),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow:
          InfoWindow(title: 'Drop-off', snippet: delivery.dropoff.address),
    ));

    if (delivery.riderLocation != null) {
      markers.add(Marker(
        markerId: const MarkerId('rider'),
        position: LatLng(delivery.riderLocation!.latitude,
            delivery.riderLocation!.longitude),
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
            title: delivery.riderName ?? 'Rider', snippet: 'Your rider'),
      ));
    }
    return markers;
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  Color get _color => switch (status) {
        'pending' => AppColors.statusPending,
        'assigned' || 'picked_up' => AppColors.statusActive,
        'in_transit' => AppColors.statusInTransit,
        'delivered' => AppColors.statusDelivered,
        'cancelled' => AppColors.statusCancelled,
        _ => AppColors.grey400,
      };

  String get _label => switch (status) {
        'pending' => 'Waiting for rider',
        'assigned' => 'Rider on the way',
        'picked_up' => 'Package picked up',
        'in_transit' => 'In transit',
        'delivered' => 'Delivered ✅',
        'cancelled' => 'Cancelled',
        _ => status,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(_label,
              style: AppTextStyles.labelMedium.copyWith(color: _color)),
        ],
      ),
    );
  }
}

class _TrackingSteps extends StatelessWidget {
  final String status;
  const _TrackingSteps({required this.status});

  int get _currentStep => switch (status) {
        'pending' => 0,
        'assigned' => 1,
        'picked_up' => 2,
        'in_transit' => 3,
        'delivered' => 4,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final steps = ['Placed', 'Assigned', 'Picked Up', 'In Transit', 'Delivered'];
    return Row(
      children: List.generate(steps.length, (i) {
        final isDone = i <= _currentStep;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: isDone ? AppColors.primary : AppColors.grey200,
                      ),
                    ),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: isDone ? AppColors.primary : AppColors.grey200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isDone ? Icons.check_rounded : Icons.circle,
                      size: isDone ? 14 : 6,
                      color: AppColors.white,
                    ),
                  ),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i < _currentStep
                            ? AppColors.primary
                            : AppColors.grey200,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                steps[i],
                style: AppTextStyles.caption.copyWith(
                  color: isDone ? AppColors.primary : AppColors.grey400,
                  fontWeight:
                      i == _currentStep ? FontWeight.w600 : FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _RiderCard extends StatelessWidget {
  final String riderName;
  final String deliveryId;

  const _RiderCard({required this.riderName, required this.deliveryId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary,
            child: Text(
              riderName[0].toUpperCase(),
              style: AppTextStyles.h4.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Rider', style: AppTextStyles.caption),
                Text(riderName, style: AppTextStyles.labelLarge),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_rounded,
                  size: 18, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAddressRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _MiniAddressRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, size: 12, color: AppColors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: AppTextStyles.bodySmall, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
