// customer_dashboard.dart
import 'package:farmer/about_page.dart';
import 'package:farmer/nutrition_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'nutrition_page.dart';
import 'about_page.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const CropsHomePage(),        // Tab 0
    const NutritionPage(),        // Tab 1
    const AboutPage(),            // Tab 2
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
// CROPS HOME PAGE (Extracted for clean code)
// ==============================================
class CropsHomePage extends StatelessWidget {
  const CropsHomePage({super.key});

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
              return _buildCropCard(data);
            },
          );
        },
      ),
    );
  }

  Widget _buildCropCard(Map<String, dynamic> crop) {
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: Colors.grey[200], height: 200, child: const Center(child: CircularProgressIndicator(color: Colors.green))),
              errorWidget: (_, __, ___) => Container(color: Colors.red[50], height: 200, child: const Icon(Icons.broken_image, size: 60, color: Colors.red)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cropName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 6),
                Text('₹${price.toStringAsFixed(0)} / kg', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.green)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade200)),
                  child: Text('Listed on $date', style: TextStyle(fontSize: 13, color: Colors.green.shade700, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 16),
                _infoRow(Icons.location_on_outlined, location),
                const SizedBox(height: 8),
                _infoRow(Icons.person_outline, farmerName),
                const SizedBox(height: 8),
                _infoRow(Icons.phone_outlined, crop['farmerContact'] ?? 'N/A'),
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
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15, color: Colors.black87), overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}