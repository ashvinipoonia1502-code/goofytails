import 'package:flutter/material.dart';
import 'subscribe_sheet.dart';
import '../services/wallet_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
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

  void _handleOneTimePurchase() async {
    final price = (widget.product['price'] as num).toDouble();
    final productName = widget.product['name'] ?? '';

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
                color: AppTheme.primaryCoral,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);

    final error = await _walletService.deductMoney(
      price,
      'Order: $productName',
    );

    if (!mounted) return;

    if (error != null) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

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
      debugPrint('Order save failed: $e');
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order placed for $productName!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.darkText),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: widget.product['category'] == 'dog'
                  ? const Color(0xFFE8F4FD)
                  : AppTheme.lightCoral,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                (widget.product['category'] ?? '').toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.product['category'] == 'dog'
                      ? const Color(0xFF3B82F6)
                      : AppTheme.primaryCoral,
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
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 300,
                  color: AppTheme.lightCoral,
                  child: const Center(
                    child: Text('🐾', style: TextStyle(fontSize: 80)),
                  ),
                ),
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
                    style: AppTheme.subHeading,
                  ),

                  const SizedBox(height: 8),

                  // PRICE
                  Text(
                    '₹${widget.product['price']?.toStringAsFixed(2) ?? '0'}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCoral,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // DESCRIPTION
                  Text('About this product', style: AppTheme.bodyBold),
                  const SizedBox(height: 8),
                  Text(
                    widget.product['description'] ?? '',
                    style: AppTheme.body.copyWith(height: 1.6),
                  ),

                  const SizedBox(height: 24),

                  // BENEFITS ROW
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.lightCoral,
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
                        backgroundColor: AppTheme.primaryCoral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ONE TIME BUY BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : _handleOneTimePurchase,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppTheme.primaryCoral),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: AppTheme.primaryCoral,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'One-time Purchase',
                              style: TextStyle(
                                color: AppTheme.primaryCoral,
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
            color: AppTheme.primaryCoral,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
