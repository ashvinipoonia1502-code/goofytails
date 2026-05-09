import 'package:flutter/material.dart';
import '../services/subscription_service.dart';
import '../services/wallet_service.dart';

class SubscribeSheet extends StatefulWidget {
  // Product details passed from shop screen
  final String productId;
  final String productName;
  final double price;

  const SubscribeSheet({
    super.key,
    required this.productId,
    required this.productName,
    required this.price,
  });

  @override
  State<SubscribeSheet> createState() => _SubscribeSheetState();
}

class _SubscribeSheetState extends State<SubscribeSheet> {
  final SubscriptionService _subService = SubscriptionService();
  final WalletService _walletService = WalletService();

  // Selected frequency — default is monthly
  String _selectedFrequency = 'monthly';

  bool _isLoading = false;

  // Calculate discounted price
  // 15% off for subscribers
  double get _discountedPrice => widget.price * 0.85;

  void _subscribe() async {
    setState(() => _isLoading = true);

    final error = await _subService.subscribe(
      productId: widget.productId,
      productName: widget.productName,
      price: widget.price,
      frequency: _selectedFrequency,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
    } else {
      // Success! Close sheet and show success message
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subscription created successfully! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DRAG HANDLE
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // PRODUCT NAME
          Text(
            widget.productName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          // PRICE ROW — original crossed out + discounted
          Row(
            children: [
              // Original price crossed out
              Text(
                '₹${widget.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 8),
              // Discounted price
              Text(
                '₹${_discountedPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B00),
                ),
              ),
              const SizedBox(width: 8),
              // 15% OFF badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '15% OFF',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // FREQUENCY SELECTOR
          const Text(
            'Delivery Frequency',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 12),

          // 3 frequency options
          _FrequencyOption(
            label: 'Weekly',
            sublabel: 'Every 7 days',
            value: 'weekly',
            selectedValue: _selectedFrequency,
            onTap: () => setState(() => _selectedFrequency = 'weekly'),
          ),
          const SizedBox(height: 8),
          _FrequencyOption(
            label: 'Every 2 Weeks',
            sublabel: 'Every 14 days',
            value: 'biweekly',
            selectedValue: _selectedFrequency,
            onTap: () => setState(() => _selectedFrequency = 'biweekly'),
          ),
          const SizedBox(height: 8),
          _FrequencyOption(
            label: 'Monthly',
            sublabel: 'Every 30 days',
            value: 'monthly',
            selectedValue: _selectedFrequency,
            onTap: () => setState(() => _selectedFrequency = 'monthly'),
          ),

          const SizedBox(height: 24),

          // WALLET BALANCE WARNING
          StreamBuilder<double>(
            stream: _walletService.getBalance(),
            builder: (context, snapshot) {
              final balance = snapshot.data ?? 0.0;
              final hasEnough = balance >= _discountedPrice;

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasEnough ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasEnough
                        ? Colors.green.shade200
                        : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasEnough
                          ? Icons.account_balance_wallet
                          : Icons.warning_outlined,
                      color: hasEnough ? Colors.green : Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasEnough
                            ? 'Wallet balance: ₹${balance.toStringAsFixed(2)} ✓'
                            : 'Insufficient balance. Add ₹${(_discountedPrice - balance).toStringAsFixed(2)} more.',
                        style: TextStyle(
                          color: hasEnough ? Colors.green : Colors.red,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // SUBSCRIBE BUTTON
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _subscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Subscribe for ₹${_discountedPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 12),

          // CANCEL BUTTON
          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}

// FREQUENCY OPTION widget
// Shows one delivery frequency choice
class _FrequencyOption extends StatelessWidget {
  final String label;
  final String sublabel;
  final String value;
  final String selectedValue;
  final VoidCallback onTap;

  const _FrequencyOption({
    required this.label,
    required this.sublabel,
    required this.value,
    required this.selectedValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selectedValue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF0E6) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF6B00) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            // Radio circle
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFFFF6B00) : Colors.grey,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFF6B00),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? const Color(0xFFFF6B00)
                        : const Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  sublabel,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
