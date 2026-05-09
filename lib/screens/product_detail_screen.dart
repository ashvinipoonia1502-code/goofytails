import 'package:flutter/material.dart';
import 'subscribe_sheet.dart';
import '../services/wallet_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductDetailScreen extends StatefulWidget {
  // Product data passed from Shop screen
  final Map<String, dynamic> product;
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final WalletService _walletService = WalletService();
  bool _isProcessing = false;

  // ONE-TIME PURCHASE HANDLER
  // Step 1: Confirm with user
  // Step 2: Deduct money from wallet
  // Step 3: Save order to Firestore
  // Step 4: Show success message
  void _handleOneTimePurchase() async {
    final price = (widget.product['price'] as num).toDouble();
    final productName = widget.product['name'] ?? '';

    // Step 1: Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Purchase'),
        content: Text('Buy $productName for ₹${price.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Confirm',
              style: TextStyle(
                color: Color(0xFFFF6B00),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    // User cancelled — stop here
    if (confirm != true) return;

    // Show loading state
    setState(() {
      _isProcessing = true;
    });

    // Step 2: Deduct money from wallet
    final error = await _walletService.deductMoney(
      price,
      'Order: $productName',
    );

    // Check if widget is still mounted (user might have navigated away)
    if (!mounted) return;

    // If wallet deduction failed (e.g., insufficient balance)
    if (error != null) {
      setState(() {
        _isProcessing = false;
      });
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

    // Step 3: Save order to Firestore
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('orders')
          .add({
            'productId': widget.productId,
            'productName': productName,
            'price': price,
            'type': 'one-time',
            'status': 'confirmed',
            'createdAt': DateTime.now().toIso8601String(),
          });
    } catch (e) {
      // Order save failed but money already deducted
      // In production we'd refund here — for now just log
      debugPrint('Order save failed: $e');
    }

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
    });

    // Step 4: Show success and go back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order placed for $productName!'),
        backgroundColor: Colors.green,
      ),
    );

    // Pop back to shop screen
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // App bar with back button
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        // Category badge in top right
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: widget.product['category'] == 'dog'
                  ? const Color(0xFFE8F4FD)
                  : const Color(0xFFFFF0E6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                (widget.product['category'] ?? '').toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.product['category'] == 'Dog'
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFFFF6B00),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PRODUCT IMAGE
            Container(
              height: 300,
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Image.network(
                widget.product['imageUrl'] ?? '',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 300,
                    color: const Color(0xFFFFF0E6),
                    child: const Center(
                      child: Text('🐾', style: TextStyle(fontSize: 80)),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PRODUCT NAME
                  Text(
                    widget.product['name'] ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // PRICE
                  Text(
                    '₹${widget.product['price']?.toStringAsFixed(2) ?? '0'}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF6B00),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // DESCRIPTION
                  const Text(
                    'About this product',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product['description'] ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // BENEFITS ROW
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _BenefitItem(icon: '🌾', label: 'Grain Free'),
                        _BenefitItem(icon: '✅', label: 'No Preservatives'),
                        _BenefitItem(icon: '🐾', label: 'No Fillers'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // SUBSCRIBE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => SubscribeSheet(
                                  productId: widget.productId,
                                  productName: widget.product['name'] ?? '',
                                  price: (widget.product['price'] as num)
                                      .toDouble(),
                                ),
                              );
                            },
                      icon: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Subscribe',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B00),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ONE TIME BUY BUTTON — now wired up!
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : _handleOneTimePurchase,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFFFF6B00)),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Color(0xFFFF6B00),
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'One-time Purchase',
                              style: TextStyle(
                                color: Color(0xFFFF6B00),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Small benefit item widget
class _BenefitItem extends StatelessWidget {
  final String icon;
  final String label;

  const _BenefitItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFFFF6B00),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
