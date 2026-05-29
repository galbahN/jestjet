import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String phone;
  final String? email;
  final String? photoUrl;
  final String role; // 'client' | 'rider' | 'admin'
  final DateTime createdAt;
  final bool isVerified;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    this.email,
    this.photoUrl,
    required this.role,
    required this.createdAt,
    this.isVerified = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] ?? '',
        fullName: map['fullName'] ?? '',
        phone: map['phone'] ?? '',
        email: map['email'],
        photoUrl: map['photoUrl'],
        role: map['role'] ?? 'client',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isVerified: map['isVerified'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'photoUrl': photoUrl,
        'role': role,
        'createdAt': Timestamp.fromDate(createdAt),
        'isVerified': isVerified,
      };
}

class AddressModel {
  final String label;
  final String address;
  final double latitude;
  final double longitude;
  final String? landmark;

  AddressModel({
    required this.label,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.landmark,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) => AddressModel(
        label: map['label'] ?? '',
        address: map['address'] ?? '',
        latitude: (map['latitude'] ?? 0).toDouble(),
        longitude: (map['longitude'] ?? 0).toDouble(),
        landmark: map['landmark'],
      );

  Map<String, dynamic> toMap() => {
        'label': label,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'landmark': landmark,
      };
}

class PackageModel {
  final String description;
  final double weightKg;
  final String category; // 'document' | 'fragile' | 'portable' | 'other'
  final bool isFragile;
  final String? specialInstructions;

  PackageModel({
    required this.description,
    required this.weightKg,
    required this.category,
    this.isFragile = false,
    this.specialInstructions,
  });

  factory PackageModel.fromMap(Map<String, dynamic> map) => PackageModel(
        description: map['description'] ?? '',
        weightKg: (map['weightKg'] ?? 0).toDouble(),
        category: map['category'] ?? 'other',
        isFragile: map['isFragile'] ?? false,
        specialInstructions: map['specialInstructions'],
      );

  Map<String, dynamic> toMap() => {
        'description': description,
        'weightKg': weightKg,
        'category': category,
        'isFragile': isFragile,
        'specialInstructions': specialInstructions,
      };
}

class DeliveryModel {
  final String id;
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String? riderId;
  final String? riderName;
  final AddressModel pickup;
  final AddressModel dropoff;
  final PackageModel package;
  final String destination; // 'Within Accra' | 'Accra to Kumasi'
  final double fee;
  final String paymentMethod;
  final String paymentStatus; // 'pending' | 'paid' | 'failed'
  final String status;
  final String? proofOfDeliveryUrl;
  final GeoPoint? riderLocation;
  final DateTime createdAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final String? trackingCode;
  final String? cancellationReason;

  DeliveryModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    this.riderId,
    this.riderName,
    required this.pickup,
    required this.dropoff,
    required this.package,
    required this.destination,
    required this.fee,
    required this.paymentMethod,
    this.paymentStatus = 'pending',
    this.status = 'pending',
    this.proofOfDeliveryUrl,
    this.riderLocation,
    required this.createdAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.trackingCode,
    this.cancellationReason,
  });

  factory DeliveryModel.fromMap(Map<String, dynamic> map, String docId) => DeliveryModel(
        id: docId,
        clientId: map['clientId'] ?? '',
        clientName: map['clientName'] ?? '',
        clientPhone: map['clientPhone'] ?? '',
        riderId: map['riderId'],
        riderName: map['riderName'],
        pickup: AddressModel.fromMap(map['pickup'] ?? {}),
        dropoff: AddressModel.fromMap(map['dropoff'] ?? {}),
        package: PackageModel.fromMap(map['package'] ?? {}),
        destination: map['destination'] ?? '',
        fee: (map['fee'] ?? 0).toDouble(),
        paymentMethod: map['paymentMethod'] ?? 'cash',
        paymentStatus: map['paymentStatus'] ?? 'pending',
        status: map['status'] ?? 'pending',
        proofOfDeliveryUrl: map['proofOfDeliveryUrl'],
        riderLocation: map['riderLocation'],
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        pickedUpAt: (map['pickedUpAt'] as Timestamp?)?.toDate(),
        deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
        trackingCode: map['trackingCode'],
        cancellationReason: map['cancellationReason'],
      );

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'riderId': riderId,
        'riderName': riderName,
        'pickup': pickup.toMap(),
        'dropoff': dropoff.toMap(),
        'package': package.toMap(),
        'destination': destination,
        'fee': fee,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'status': status,
        'proofOfDeliveryUrl': proofOfDeliveryUrl,
        'riderLocation': riderLocation,
        'createdAt': Timestamp.fromDate(createdAt),
        'pickedUpAt': pickedUpAt != null ? Timestamp.fromDate(pickedUpAt!) : null,
        'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
        'trackingCode': trackingCode,
        'cancellationReason': cancellationReason,
      };

  DeliveryModel copyWith({
    String? riderId,
    String? riderName,
    String? status,
    String? paymentStatus,
    String? proofOfDeliveryUrl,
    GeoPoint? riderLocation,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
  }) =>
      DeliveryModel(
        id: id,
        clientId: clientId,
        clientName: clientName,
        clientPhone: clientPhone,
        riderId: riderId ?? this.riderId,
        riderName: riderName ?? this.riderName,
        pickup: pickup,
        dropoff: dropoff,
        package: package,
        destination: destination,
        fee: fee,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        status: status ?? this.status,
        proofOfDeliveryUrl: proofOfDeliveryUrl ?? this.proofOfDeliveryUrl,
        riderLocation: riderLocation ?? this.riderLocation,
        createdAt: createdAt,
        pickedUpAt: pickedUpAt ?? this.pickedUpAt,
        deliveredAt: deliveredAt ?? this.deliveredAt,
        trackingCode: trackingCode,
        cancellationReason: cancellationReason,
      );
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // 'delivery_update' | 'payment' | 'promo' | 'system'
  final String? deliveryId;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.deliveryId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) =>
      NotificationModel(
        id: docId,
        userId: map['userId'] ?? '',
        title: map['title'] ?? '',
        body: map['body'] ?? '',
        type: map['type'] ?? 'system',
        deliveryId: map['deliveryId'],
        isRead: map['isRead'] ?? false,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'deliveryId': deliveryId,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}