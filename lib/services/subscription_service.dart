import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'wallet_service.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final WalletService _walletService = WalletService();

  // Get current user ID — null-safe
  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  // Path to this user's subscriptions
  CollectionReference get _subsRef =>
      _firestore.collection('users').doc(_userId).collection('subscriptions');

  // SUBSCRIBE TO A PRODUCT
  // This is the main function
  // It does 3 things:
  // 1. Checks wallet balance
  // 2. Deducts money
  // 3. Creates subscription record
  Future<String?> subscribe({
    required String productId,
    required String productName,
    required double price,
    required String frequency,
    // frequency = 'weekly', 'biweekly', or 'monthly'
  }) async {
    try {
      // Calculate discounted price
      // Subscribers get 15% off
      final discountedPrice = price * 0.85;

      // Try to deduct money from wallet
      // If not enough balance → this returns an error message
      final error = await _walletService.deductMoney(
        discountedPrice,
        'Subscription: $productName',
      );

      // If deduction failed → return the error
      if (error != null) return error;

      // Calculate next billing date based on frequency
      final now = DateTime.now();
      DateTime nextBillingDate;

      if (frequency == 'weekly') {
        // Next billing = 7 days from now
        nextBillingDate = now.add(const Duration(days: 7));
      } else if (frequency == 'biweekly') {
        // Next billing = 14 days from now
        nextBillingDate = now.add(const Duration(days: 14));
      } else {
        // Monthly = 30 days from now
        nextBillingDate = now.add(const Duration(days: 30));
      }

      // Create subscription document in Firestore
      await _subsRef.add({
        'productId': productId,
        'productName': productName,
        'originalPrice': price,
        // Original price before discount
        'discountedPrice': discountedPrice,
        // What they actually pay
        'frequency': frequency,
        'status': 'active',
        // active, paused, cancelled
        'startDate': now.toIso8601String(),
        'nextBillingDate': nextBillingDate.toIso8601String(),
        'createdAt': now.toIso8601String(),
      });

      // null means success
      return null;
    } catch (e) {
      return 'Failed to subscribe. Please try again.';
    }
  }

  // GET ALL SUBSCRIPTIONS — live stream
  Stream<QuerySnapshot> getSubscriptions() {
    // If user logged out → return empty stream (no crash)
    if (_userId == null) return const Stream.empty();
    return _subsRef.orderBy('createdAt', descending: true).snapshots();
  }

  // PAUSE SUBSCRIPTION
  Future<String?> pauseSubscription(String subscriptionId) async {
    try {
      await _subsRef.doc(subscriptionId).update({'status': 'paused'});
      return null;
    } catch (e) {
      return 'Failed to pause subscription';
    }
  }

  // RESUME SUBSCRIPTION
  Future<String?> resumeSubscription(String subscriptionId) async {
    try {
      await _subsRef.doc(subscriptionId).update({'status': 'active'});
      return null;
    } catch (e) {
      return 'Failed to resume subscription';
    }
  }

  // CANCEL SUBSCRIPTION
  Future<String?> cancelSubscription(String subscriptionId) async {
    try {
      await _subsRef.doc(subscriptionId).update({'status': 'cancelled'});
      return null;
    } catch (e) {
      return 'Failed to cancel subscription';
    }
  }
}
