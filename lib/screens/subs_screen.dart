import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';

class SubsScreen extends StatelessWidget {
  const SubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subService = SubscriptionService();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: AppTheme.screenHeader(
                title: 'SUBSCRIPTIONS',
                subtitle: 'Never run out of pet food again',
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: subService.getSubscriptions(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryCoral,
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _buildEmptyState();
                  }

                  final subs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['status'] != 'cancelled';
                  }).toList();

                  if (subs.isEmpty) return _buildEmptyState();

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: subs.length,
                    itemBuilder: (context, index) {
                      final data = subs[index].data() as Map<String, dynamic>;
                      final subId = subs[index].id;
                      return _SubCard(
                        data: data,
                        subId: subId,
                        subService: subService,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.lightGrey),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No active subscriptions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Subscribe to your favorite products\nand save up to 15% on every order.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: AppTheme.primaryButton,
                    child: const Text(
                      'Browse Shop',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          Align(
            alignment: Alignment.centerLeft,
            child: Text('Why Subscribe?', style: AppTheme.subHeading),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _WhyCard(title: 'Save 15%', subtitle: 'On every order'),
              _WhyCard(title: 'Flexible', subtitle: 'Pause anytime'),
              _WhyCard(title: 'Priority', subtitle: 'Stock reserved'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String subId;
  final SubscriptionService subService;

  const _SubCard({
    required this.data,
    required this.subId,
    required this.subService,
  });

  @override
  Widget build(BuildContext context) {
    final status = data['status'] ?? 'active';
    final isActive = status == 'active';
    final isPaused = status == 'paused';
    final isCancelled = status == 'cancelled';

    String nextBilling = '';
    if (data['nextBillingDate'] != null) {
      final date = DateTime.parse(data['nextBillingDate']);
      nextBilling = '${date.day}/${date.month}/${date.year}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NAME + STATUS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    data['productName'] ?? '',
                    style: AppTheme.bodyBold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.shade50
                        : isPaused
                        ? Colors.orange.shade50
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? Colors.green
                          : isPaused
                          ? Colors.orange
                          : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // PRICE ROW
            Row(
              children: [
                Text(
                  '₹${(data['discountedPrice'] as num).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryCoral,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${(data['originalPrice'] as num).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundGrey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    data['frequency']?.toUpperCase() ?? '',
                    style: AppTheme.caption.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            if (!isCancelled)
              Text('Next delivery: $nextBilling', style: AppTheme.caption),

            const SizedBox(height: 16),

            if (!isCancelled)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        if (isActive) {
                          await subService.pauseSubscription(subId);
                        } else {
                          await subService.resumeSubscription(subId);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(color: AppTheme.primaryCoral),
                      ),
                      child: Text(
                        isActive ? 'Pause' : 'Resume',
                        style: TextStyle(
                          color: AppTheme.primaryCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Cancel Subscription'),
                            content: const Text(
                              'Are you sure you want to cancel?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('No'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Yes, Cancel',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await subService.cancelSubscription(subId);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _WhyCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _WhyCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppTheme.primaryCoral,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: AppTheme.caption),
      ],
    );
  }
}
