import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/delivery_model.dart';
import '../constants/app_constants.dart';
import 'auth_provider.dart';

// Delivery draft state (for create flow)
class DeliveryDraftNotifier extends StateNotifier<DeliveryDraft> {
  DeliveryDraftNotifier() : super(const DeliveryDraft());

  void setRoute(String route) {
    final price = route == AppConstants.routeKumasi
        ? AppConstants.kumasiPrice
        : AppConstants.accraStdPrice;
    state = state.copyWith(route: route, price: price);
  }

  void setAddresses(String pickup, String dropoff) =>
      state = state.copyWith(pickupAddress: pickup, dropoffAddress: dropoff);

  void setPackageDetails({
    required String type,
    required double weight,
    required String description,
  }) => state = state.copyWith(
      packageType: type, weight: weight, description: description);

  void setPaymentMethod(String method) =>
      state = state.copyWith(paymentMethod: method);

  void reset() => state = const DeliveryDraft();
}

final deliveryDraftProvider =
    StateNotifierProvider<DeliveryDraftNotifier, DeliveryDraft>(
  (_) => DeliveryDraftNotifier(),
);

// Submit delivery to Firestore
final deliveryServiceProvider = Provider((ref) => DeliveryService(ref));

class DeliveryService {
  final Ref _ref;
  final _db = FirebaseFirestore.instance;

  DeliveryService(this._ref);

  Future<String> submitDelivery() async {
    final draft = _ref.read(deliveryDraftProvider);
    final user = _ref.read(authServiceProvider).currentUser;
    if (user == null) throw Exception('Not authenticated');

    final doc = _db.collection(AppConstants.colDeliveries).doc();
    final delivery = DeliveryModel(
      id: doc.id,
      clientId: user.uid,
      pickupAddress: draft.pickupAddress,
      dropoffAddress: draft.dropoffAddress,
      packageType: draft.packageType,
      weight: draft.weight,
      description: draft.description,
      paymentMethod: draft.paymentMethod,
      route: draft.route,
      price: draft.price,
      status: DeliveryStatus.pending,
      createdAt: DateTime.now(),
    );
    await doc.set(delivery.toMap());
    _ref.read(deliveryDraftProvider.notifier).reset();
    return doc.id;
  }
}

// Stream all deliveries for current user
final userDeliveriesProvider = StreamProvider<List<DeliveryModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return FirebaseFirestore.instance
      .collection(AppConstants.colDeliveries)
      .where('clientId', isEqualTo: user.uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(DeliveryModel.fromFirestore).toList());
});

// Stream single delivery for tracking
final deliveryTrackingProvider =
    StreamProvider.family<DeliveryModel?, String>((ref, id) {
  return FirebaseFirestore.instance
      .collection(AppConstants.colDeliveries)
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? DeliveryModel.fromFirestore(d) : null);
});
