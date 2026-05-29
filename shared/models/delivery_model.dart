import 'package:cloud_firestore/cloud_firestore.dart';

enum DeliveryStatus {
  pending,
  assigned,
  pickedUp,
  inTransit,
  delivered,
  cancelled,
}

class DeliveryModel {
  final String id;
  final String clientId;
  final String? riderId;
  final String pickupAddress;
  final String dropoffAddress;
  final String packageType;
  final double weight;
  final String description;
  final String paymentMethod;
  final String route;
  final double price;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime? estimatedDelivery;
  final String? proofImageUrl;
  final double? riderLat;
  final double? riderLng;

  const DeliveryModel({
    required this.id,
    required this.clientId,
    this.riderId,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.packageType,
    required this.weight,
    required this.description,
    required this.paymentMethod,
    required this.route,
    required this.price,
    required this.status,
    required this.createdAt,
    this.estimatedDelivery,
    this.proofImageUrl,
    this.riderLat,
    this.riderLng,
  });

  String get statusLabel {
    switch (status) {
      case DeliveryStatus.pending:    return 'Pending';
      case DeliveryStatus.assigned:   return 'Rider Assigned';
      case DeliveryStatus.pickedUp:   return 'Picked Up';
      case DeliveryStatus.inTransit:  return 'In Transit';
      case DeliveryStatus.delivered:  return 'Delivered';
      case DeliveryStatus.cancelled:  return 'Cancelled';
    }
  }

  bool get isActive =>
      status != DeliveryStatus.delivered &&
      status != DeliveryStatus.cancelled;

  factory DeliveryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return DeliveryModel(
      id: doc.id,
      clientId: d['clientId'] ?? '',
      riderId: d['riderId'],
      pickupAddress: d['pickupAddress'] ?? '',
      dropoffAddress: d['dropoffAddress'] ?? '',
      packageType: d['packageType'] ?? '',
      weight: (d['weight'] as num?)?.toDouble() ?? 0,
      description: d['description'] ?? '',
      paymentMethod: d['paymentMethod'] ?? '',
      route: d['route'] ?? 'accra',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      status: DeliveryStatus.values.firstWhere(
        (e) => e.name == d['status'],
        orElse: () => DeliveryStatus.pending,
      ),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estimatedDelivery: (d['estimatedDelivery'] as Timestamp?)?.toDate(),
      proofImageUrl: d['proofImageUrl'],
      riderLat: (d['riderLat'] as num?)?.toDouble(),
      riderLng: (d['riderLng'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
    'clientId': clientId,
    'riderId': riderId,
    'pickupAddress': pickupAddress,
    'dropoffAddress': dropoffAddress,
    'packageType': packageType,
    'weight': weight,
    'description': description,
    'paymentMethod': paymentMethod,
    'route': route,
    'price': price,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
    'estimatedDelivery':
        estimatedDelivery != null ? Timestamp.fromDate(estimatedDelivery!) : null,
    'proofImageUrl': proofImageUrl,
    'riderLat': riderLat,
    'riderLng': riderLng,
  };
}

// Draft used when creating a new delivery
class DeliveryDraft {
  final String pickupAddress;
  final String dropoffAddress;
  final String packageType;
  final double weight;
  final String description;
  final String paymentMethod;
  final String route;
  final double price;

  const DeliveryDraft({
    this.pickupAddress = '',
    this.dropoffAddress = '',
    this.packageType = '',
    this.weight = 0,
    this.description = '',
    this.paymentMethod = '',
    this.route = '',
    this.price = 0,
  });

  DeliveryDraft copyWith({
    String? pickupAddress,
    String? dropoffAddress,
    String? packageType,
    double? weight,
    String? description,
    String? paymentMethod,
    String? route,
    double? price,
  }) => DeliveryDraft(
    pickupAddress: pickupAddress ?? this.pickupAddress,
    dropoffAddress: dropoffAddress ?? this.dropoffAddress,
    packageType: packageType ?? this.packageType,
    weight: weight ?? this.weight,
    description: description ?? this.description,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    route: route ?? this.route,
    price: price ?? this.price,
  );

  bool get isRouteSelected => route.isNotEmpty;
}
