import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WalletService {
  // Our connection to Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user ID — null-safe
  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  // This is the path to this user's wallet document
  // users → userId → wallet → data
  DocumentReference get _walletRef => _firestore
      .collection('users')
      .doc(_userId)
      .collection('wallet')
      .doc('data');

  // This is the path to this user's transactions
  // users → userId → transactions → (list of transactions)
  CollectionReference get _transactionsRef =>
      _firestore.collection('users').doc(_userId).collection('transactions');

  // GET WALLET BALANCE — returns a live stream
  Stream<double> getBalance() {
    // If user logged out → return 0 (no crash)
    if (_userId == null) return Stream.value(0.0);
    return _walletRef.snapshots().map((snapshot) {
      if (!snapshot.exists) return 0.0;
      final data = snapshot.data() as Map<String, dynamic>;
      return (data['balance'] ?? 0).toDouble();
    });
  }

  // ADD MONEY to wallet
  // amount = how much to add
  // This runs as a Firestore transaction
  // Transaction means: either ALL steps succeed, or NONE do
  // This prevents duplicate money being added
  Future<String?> addMoney(double amount) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Step 1 — Read current wallet data
        final walletSnapshot = await transaction.get(_walletRef);

        double currentBalance = 0;
        if (walletSnapshot.exists) {
          final data = walletSnapshot.data() as Map<String, dynamic>;
          currentBalance = (data['balance'] ?? 0).toDouble();
        }

        // Step 2 — Calculate new balance
        final newBalance = currentBalance + amount;

        // Step 3 — Update wallet with new balance
        transaction.set(_walletRef, {
          'balance': newBalance,
          'updatedAt': DateTime.now().toIso8601String(),
        });

        // Step 4 — Create transaction record
        // Every money change must be logged
        final transactionDoc = _transactionsRef.doc();
        transaction.set(transactionDoc, {
          'amount': amount,
          'type': 'credit',
          // credit = money coming IN
          'description': 'Money added to wallet',
          'balanceAfter': newBalance,
          'createdAt': DateTime.now().toIso8601String(),
        });
      });

      // null means success
      return null;
    } catch (e) {
      return 'Failed to add money. Please try again.';
    }
  }

  // DEDUCT MONEY from wallet
  // Used when user subscribes or buys a product
  Future<String?> deductMoney(double amount, String description) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Step 1 — Read current balance
        final walletSnapshot = await transaction.get(_walletRef);

        if (!walletSnapshot.exists) {
          throw Exception('Wallet not found');
        }

        final data = walletSnapshot.data() as Map<String, dynamic>;
        final currentBalance = (data['balance'] ?? 0).toDouble();

        // Step 2 — Check if enough balance
        // NEVER allow negative balance
        if (currentBalance < amount) {
          throw Exception('Insufficient balance');
        }

        // Step 3 — Calculate new balance
        final newBalance = currentBalance - amount;

        // Step 4 — Update wallet
        transaction.update(_walletRef, {
          'balance': newBalance,
          'updatedAt': DateTime.now().toIso8601String(),
        });

        // Step 5 — Log the transaction
        final transactionDoc = _transactionsRef.doc();
        transaction.set(transactionDoc, {
          'amount': amount,
          'type': 'debit',
          // debit = money going OUT
          'description': description,
          'balanceAfter': newBalance,
          'createdAt': DateTime.now().toIso8601String(),
        });
      });

      return null;
    } catch (e) {
      if (e.toString().contains('Insufficient balance')) {
        return 'Insufficient wallet balance';
      }
      return 'Failed to process payment. Please try again.';
    }
  }

  // GET TRANSACTIONS — returns live list of all transactions
  Stream<QuerySnapshot> getTransactions() {
    // If user logged out → return empty stream (no crash)
    if (_userId == null) return const Stream.empty();
    return _transactionsRef.orderBy('createdAt', descending: true).snapshots();
  }
}
