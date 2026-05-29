import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../constants/app_constants.dart';

// Raw Firebase auth state
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Current Firestore user profile
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;
  if (user == null) return null;
  final doc = await FirebaseFirestore.instance
      .collection(AppConstants.colUsers)
      .doc(user.uid)
      .get();
  if (!doc.exists) return null;
  return UserModel.fromFirestore(doc);
});

// Auth service
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String? _verificationId;

  Future<void> sendOtp({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) => onError(e.message ?? 'Verification failed'),
      codeSent: (vId, _) {
        _verificationId = vId;
        onCodeSent(vId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<bool> verifyOtp(String otp) async {
    if (_verificationId == null) return false;
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      await _auth.signInWithCredential(credential);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveUserProfile(UserModel user) async {
    await _db
        .collection(AppConstants.colUsers)
        .doc(user.id)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();

  User? get currentUser => _auth.currentUser;
}

final authServiceProvider = Provider<AuthService>((_) => AuthService());
