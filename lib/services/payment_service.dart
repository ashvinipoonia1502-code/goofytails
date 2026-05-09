import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'wallet_service.dart';

class PaymentService {
  late Razorpay _razorpay;
  final WalletService _walletService = WalletService();

  // Stores amount between openPayment and success callback
  double _pendingAmount = 0;

  Function(double amount)? onSuccess;
  Function(String error)? onError;

  PaymentService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openPayment({
    required double amount,
    required String userEmail,
    required String userName,
  }) {
    _pendingAmount = amount;
    final amountInPaise = (amount * 100).toInt();

    var options = {
      'key': 'rzp_test_Sky2isdQMcoKyo',
      'amount': amountInPaise,
      'name': 'GoofyTails',
      'description': 'Wallet Top-up',
      'prefill': {'contact': '', 'email': userEmail},
      'theme': {'color': '#FF6B00'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      onError?.call('Failed to open payment. Please try again.');
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) async {
    // Guard — if called twice, second call does nothing
    if (_pendingAmount <= 0) return;

    final amount = _pendingAmount;
    _pendingAmount = 0; // Reset immediately

    // Add money to wallet HERE — only one place
    final error = await _walletService.addMoney(amount);

    if (error == null) {
      onSuccess?.call(amount);
    } else {
      onError?.call(error);
    }
  }

  void _handleError(PaymentFailureResponse response) {
    _pendingAmount = 0;
    onError?.call(response.message ?? 'Payment failed');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _pendingAmount = 0;
    onError?.call('External wallet selected');
  }

  void dispose() {
    _razorpay.clear();
  }
}
