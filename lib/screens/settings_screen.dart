import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _deliveryUpdates = true;
  bool _subscriptionReminders = true;
  bool _promotionalOffers = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPrefs();
  }

  Future<void> _loadNotificationPrefs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('notifications')
          .get();
      if (doc.exists && mounted) {
        final data = doc.data()!;
        setState(() {
          _deliveryUpdates = data['deliveryUpdates'] ?? true;
          _subscriptionReminders = data['subscriptionReminders'] ?? true;
          _promotionalOffers = data['promotionalOffers'] ?? false;
          _loading = false;
        });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveNotificationPref(String key, bool value) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('settings')
        .doc('notifications')
        .set({key: value}, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.darkText),
        title: Text('Settings', style: AppTheme.subHeading),
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: AppTheme.primaryCoral),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ACCOUNT
                  _buildSectionTitle('Account'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.lightCoral,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person,
                            color: AppTheme.primaryCoral,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.email ?? user?.phoneNumber ?? 'User',
                                style: AppTheme.bodyBold,
                              ),
                              const SizedBox(height: 2),
                              Text('Logged in', style: AppTheme.caption),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ADDRESS BOOK
                  _buildSectionTitle('Address Book'),
                  _buildAddressList(user),

                  const SizedBox(height: 24),

                  // NOTIFICATIONS
                  _buildSectionTitle('Notifications'),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildToggleTile(
                          icon: Icons.local_shipping_outlined,
                          title: 'Delivery Updates',
                          subtitle: 'Get notified about order status',
                          value: _deliveryUpdates,
                          onChanged: (val) {
                            setState(() => _deliveryUpdates = val);
                            _saveNotificationPref('deliveryUpdates', val);
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        _buildToggleTile(
                          icon: Icons.notifications_outlined,
                          title: 'Subscription Reminders',
                          subtitle: 'Reminders before next delivery',
                          value: _subscriptionReminders,
                          onChanged: (val) {
                            setState(() => _subscriptionReminders = val);
                            _saveNotificationPref('subscriptionReminders', val);
                          },
                        ),
                        const Divider(height: 1, indent: 56),
                        _buildToggleTile(
                          icon: Icons.local_offer_outlined,
                          title: 'Promotional Offers',
                          subtitle: 'Deals and member-only discounts',
                          value: _promotionalOffers,
                          onChanged: (val) {
                            setState(() => _promotionalOffers = val);
                            _saveNotificationPref('promotionalOffers', val);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ABOUT
                  _buildSectionTitle('About'),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildLinkTile(
                          icon: Icons.info_outline,
                          title: 'App Version',
                          trailing: '1.0.0',
                        ),
                        const Divider(height: 1, indent: 56),
                        _buildLinkTile(
                          icon: Icons.privacy_tip_outlined,
                          title: 'Privacy Policy',
                          onTap: () {},
                        ),
                        const Divider(height: 1, indent: 56),
                        _buildLinkTile(
                          icon: Icons.description_outlined,
                          title: 'Terms of Service',
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.caption.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildAddressList(User? user) {
    if (user == null) return const SizedBox.shrink();
    return Column(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('addresses')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryCoral,
                  ),
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.location_off_outlined,
                      size: 40,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    Text('No addresses saved', style: AppTheme.caption),
                  ],
                ),
              );
            }
            final addresses = snapshot.data!.docs;
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: addresses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final doc = entry.value;
                  final data = doc.data() as Map<String, dynamic>;
                  return Column(
                    children: [
                      if (index > 0) const Divider(height: 1, indent: 56),
                      _buildAddressTile(doc.id, data, user.uid),
                    ],
                  );
                }).toList(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _showAddAddressSheet(user.uid),
            icon: Icon(Icons.add, color: AppTheme.primaryCoral),
            label: Text(
              'Add New Address',
              style: TextStyle(
                color: AppTheme.primaryCoral,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: AppTheme.primaryCoral),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressTile(
    String addressId,
    Map<String, dynamic> data,
    String userId,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.lightCoral,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.location_on, color: AppTheme.primaryCoral, size: 20),
      ),
      title: Text(data['label'] ?? 'Address', style: AppTheme.bodyBold),
      subtitle: Text(
        data['fullAddress'] ?? '',
        style: AppTheme.caption,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
        onPressed: () => _deleteAddress(userId, addressId),
      ),
    );
  }

  Future<void> _deleteAddress(String userId, String addressId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    }
  }

  void _showAddAddressSheet(String userId) {
    final labelController = TextEditingController();
    final addressController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Text('Add New Address', style: AppTheme.subHeading),
              const SizedBox(height: 20),
              Text(
                'LABEL',
                style: AppTheme.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: labelController,
                decoration: InputDecoration(
                  hintText: 'Home, Office, etc.',
                  filled: true,
                  fillColor: AppTheme.backgroundGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'FULL ADDRESS',
                style: AppTheme.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: addressController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Street, City, State, PIN',
                  filled: true,
                  fillColor: AppTheme.backgroundGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    final label = labelController.text.trim();
                    final address = addressController.text.trim();
                    if (label.isEmpty || address.isEmpty) return;
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(userId)
                        .collection('addresses')
                        .add({
                          'label': label,
                          'fullAddress': address,
                          'createdAt': DateTime.now().toIso8601String(),
                        });
                    if (context.mounted) Navigator.pop(context);
                  },
                  style: AppTheme.primaryButton,
                  child: Text('Save Address', style: AppTheme.buttonText),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.lightCoral,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppTheme.primaryCoral, size: 20),
      ),
      title: Text(title, style: AppTheme.bodyBold),
      subtitle: Text(subtitle, style: AppTheme.caption),
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.primaryCoral,
    );
  }

  Widget _buildLinkTile({
    required IconData icon,
    required String title,
    String? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.lightCoral,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppTheme.primaryCoral, size: 20),
      ),
      title: Text(title, style: AppTheme.bodyBold),
      trailing: trailing != null
          ? Text(trailing, style: AppTheme.caption)
          : const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
