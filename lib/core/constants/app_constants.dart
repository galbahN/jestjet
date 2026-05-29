class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'JestJet';
  static const String slogan = 'Affordable delivery jetting to your doorstep';

  // Pricing
  static const double accraMinFee = 40.0;
  static const double accraMaxFee = 50.0;
  static const double kumasiFixedFee = 45.0;
  static const double kumasiMaxWeightKg = 10.0;

  // Delivery Time
  static const String deliveryTimeRange = '24 - 72 hours';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String deliveriesCollection = 'deliveries';
  static const String notificationsCollection = 'notifications';
  static const String ridersCollection = 'riders';
  static const String paymentsCollection = 'payments';

  // Shared Prefs Keys
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyUserId = 'user_id';
  static const String keyUserToken = 'user_token';

  // Order Status
  static const String statusPending = 'pending';
  static const String statusAssigned = 'assigned';
  static const String statusPickedUp = 'picked_up';
  static const String statusInTransit = 'in_transit';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  // Payment Methods
  static const String paymentMobileMoney = 'mobile_money';
  static const String paymentCard = 'card';
  static const String paymentCash = 'cash';

  // Destinations
  static const String destinationAccra = 'Within Accra';
  static const String destinationKumasi = 'Accra to Kumasi';

  // Support
  static const String supportPhone = '+233XXXXXXXXX';
  static const String supportEmail = 'support@jestjet.com';
  static const String supportWhatsApp = '+233XXXXXXXXX';

  // Google Maps
  static const double accraLat = 5.6037;
  static const double accraLng = -0.1870;
  static const double defaultZoom = 14.0;

  // Paystack
  static const String paystackPublicKey = 'pk_test_xxxxxxxxxxxxxxxxxxxx';
  static const String currency = 'GHS';
}