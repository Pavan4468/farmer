// customer_dashboard.dart
import 'package:farmer/about_page.dart';
import 'package:farmer/nutrition_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
     CropsHomePage(),
    const NutritionPage(),
    const AboutPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 20,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_florist_rounded),
            label: 'Nutrition',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_rounded),
            label: 'About',
          ),
        ],
      ),
    );
  }
}

// ==============================================
// CROPS HOME PAGE WITH SIMPLE ORDER
// ==============================================
class CropsHomePage extends StatelessWidget {
   CropsHomePage({super.key});

  // Controllers for name & phone
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Show order dialog
  void _showOrderDialog(BuildContext context, Map<String, dynamic> crop) {
    int quantity = 1;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              'Order ${crop['name']}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Price
                  Text('Price: ₹${crop['price']} / kg', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),

                  // Quantity Selector
                  const Text('Select Quantity (kg):', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () => setStateDialog(() => quantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle, color: Colors.green),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Text(
                          '$quantity kg',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setStateDialog(() => quantity++),
                        icon: const Icon(Icons.add_circle, color: Colors.green),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Total
                  Text(
                    'Total: ₹${(quantity * (crop['price'] as num)).toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 20),

                  // Name Field
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Your Name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.person, color: Colors.green),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Phone Field
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.phone, color: Colors.green),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _nameController.clear();
                  _phoneController.clear();
                  Navigator.pop(ctx);
                },
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () {
                  final name = _nameController.text.trim();
                  final phone = _phoneController.text.trim();

                  if (name.isEmpty || phone.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter name and phone')),
                    );
                    return;
                  }

                  Navigator.pop(ctx);
                  _placeOrder(context, crop, quantity, name, phone);
                },
                child: const Text('Place Order', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  // Place order in Firestore (No Auth)
  Future<void> _placeOrder(
    BuildContext context,
    Map<String, dynamic> crop,
    int quantity,
    String customerName,
    String customerPhone,
  ) async {
    try {
      final totalPrice = quantity * (crop['price'] as num).toDouble();

      await FirebaseFirestore.instance.collection('orders').add({
        'cropId': crop['id'] ?? '',
        'cropName': crop['name'],
        'imageUrl': crop['imageUrl'],
        'pricePerKg': crop['price'],
        'quantity': quantity,
        'totalPrice': totalPrice,
        'farmerId': crop['farmerId'] ?? '',
        'farmerName': crop['farmerName'],
        'farmerContact': crop['farmerContact'],
        'customerName': customerName,
        'customerPhone': customerPhone,
        'status': 'pending',
        'orderedAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _phoneController.clear();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Order placed successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Fresh Crops'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('crops')
            .orderBy('uploadedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No crops available yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
            );
          }

          final crops = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: crops.length,
            itemBuilder: (ctx, i) {
              final data = crops[i].data() as Map<String, dynamic>;
              data['id'] = crops[i].id;
              return _buildCropCard(context, data);
            },
          );
        },
      ),
    );
  }

  Widget _buildCropCard(BuildContext context, Map<String, dynamic> crop) {
    final String imageUrl = crop['imageUrl'] ?? '';
    final String cropName = crop['name'] ?? 'Unknown Crop';
    final double price = (crop['price'] is num) ? (crop['price'] as num).toDouble() : 0.0;
    final String location = crop['location'] ?? 'Unknown';
    final String farmerName = crop['farmerName'] ?? 'Farmer';
    final Timestamp? timestamp = crop['uploadedAt'] as Timestamp?;
    final String date = timestamp != null ? DateFormat('d MMM').format(timestamp.toDate()) : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Crop Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: Colors.grey[200],
                height: 200,
                child: const Center(child: CircularProgressIndicator(color: Colors.green)),
              ),
              errorWidget: (_, __, ___) => Container(
                color: Colors.red[50],
                height: 200,
                child: const Icon(Icons.broken_image, size: 60, color: Colors.red),
              ),
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cropName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 6),
                Text('₹${price.toStringAsFixed(0)} / kg',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.green)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200)),
                  child: Text('Listed on $date',
                      style: TextStyle(fontSize: 13, color: Colors.green.shade700, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 16),
                _infoRow(Icons.location_on_outlined, location),
                const SizedBox(height: 8),
                _infoRow(Icons.person_outline, farmerName),
                const SizedBox(height: 8),
                _infoRow(Icons.phone_outlined, crop['farmerContact'] ?? 'N/A'),
                const SizedBox(height: 16),

                // ORDER BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _nameController.clear();
                      _phoneController.clear();
                      _showOrderDialog(context, crop);
                    },
                    icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                    label: const Text('Order Now', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.green.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}