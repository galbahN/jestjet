import '../models/models.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ──────────────────────────────────────────────
  // Create Delivery
  // ──────────────────────────────────────────────
  Future<DeliveryModel> createDelivery(DeliveryModel delivery) async {
    final docRef = _firestore.collection(AppConstants.deliveriesCollection).doc();
    final trackingCode = _generateTrackingCode();
    final newDelivery = DeliveryModel(
      id: docRef.id,
      clientId: delivery.clientId,
      clientName: delivery.clientName,
      clientPhone: delivery.clientPhone,
      pickup: delivery.pickup,
      dropoff: delivery.dropoff,
      package: delivery.package,
      destination: delivery.destination,
      fee: delivery.fee,
      paymentMethod: delivery.paymentMethod,
      createdAt: DateTime.now(),
      trackingCode: trackingCode,
    );
    await docRef.set(newDelivery.toMap());
    return newDelivery;
  }

  // ──────────────────────────────────────────────
  // Get Client Deliveries
  // ──────────────────────────────────────────────
  Stream<List<DeliveryModel>> watchClientDeliveries(String clientId) {
    return _firestore
        .collection(AppConstants.deliveriesCollection)
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => DeliveryModel.fromMap(d.data(), d.id)).toList());
  }

  Future<List<DeliveryModel>> getClientDeliveries(String clientId) async {
    final snap = await _firestore
        .collection(AppConstants.deliveriesCollection)
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => DeliveryModel.fromMap(d.data(), d.id)).toList();
  }

  // ──────────────────────────────────────────────
  // Watch Single Delivery (for live tracking)
  // ──────────────────────────────────────────────
  Stream<DeliveryModel?> watchDelivery(String deliveryId) {
    return _firestore
        .collection(AppConstants.deliveriesCollection)
        .doc(deliveryId)
        .snapshots()
        .map((d) => d.exists ? DeliveryModel.fromMap(d.data()!, d.id) : null);
  }

  Future<DeliveryModel?> getDelivery(String deliveryId) async {
    final d = await _firestore
        .collection(AppConstants.deliveriesCollection)
        .doc(deliveryId)
        .get();
    if (!d.exists) return null;
    return DeliveryModel.fromMap(d.data()!, d.id);
  }

  // ──────────────────────────────────────────────
  // Cancel Delivery
  // ──────────────────────────────────────────────
  Future<void> cancelDelivery(String deliveryId, String reason) async {
    await _firestore
        .collection(AppConstants.deliveriesCollection)
        .doc(deliveryId)
        .update({
      'status': AppConstants.statusCancelled,
      'cancellationReason': reason,
    });
  }

  // ──────────────────────────────────────────────
  // Calculate Fee
  // ──────────────────────────────────────────────
  double calculateFee(String destination, double weightKg) {
    if (destination == AppConstants.destinationKumasi) {
      if (weightKg <= AppConstants.kumasiMaxWeightKg) {
        return AppConstants.kumasiFixedFee;
      }
      // Extra charge for overweight - TBD business logic
      return AppConstants.kumasiFixedFee + (weightKg - AppConstants.kumasiMaxWeightKg) * 5;
    }
    // Within Accra: fixed 40-50, using 45 as default
    return 45.0;
  }

  String _generateTrackingCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final code = List.generate(
      8,
      (i) => chars[DateTime.now().microsecondsSinceEpoch % chars.length],
    ).join();
    return 'JJ$code';
  }
}