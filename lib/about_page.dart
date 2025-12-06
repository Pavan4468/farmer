// about_page.dart
import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('About AgriConnect'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          children: [

            // Logo
            const CircleAvatar(
              radius: 70,
              backgroundColor: Colors.green,
              child: Icon(Icons.agriculture_rounded, size: 90, color: Colors.white),
            ),
            const SizedBox(height: 24),

            const Text(
              'AgriConnect',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 12),

            Text(
              'Bridging the Gap Between Farmers & Customers',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey[700], height: 1.5),
            ),
            const SizedBox(height: 32),

            // Mission
            _buildSectionCard(
              title: "Our Mission",
              icon: Icons.lightbulb_outline,
              content:
                  "To eliminate middlemen and ensure farmers get fair prices while customers receive fresh, chemical-free produce directly from the farm.",
            ),
            const SizedBox(height: 20),

            // Vision
            _buildSectionCard(
              title: "Our Vision",
              icon: Icons.visibility_outlined,
              content:
                  "A transparent, sustainable, and digital agricultural ecosystem where every farmer thrives and every family eats healthy, local food.",
            ),
            const SizedBox(height: 32),

            // Why Choose Us – Grid
            Text(
              "Why Choose AgriConnect?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
            ),
            const SizedBox(height: 20),

            // 2-column responsive grid (no overflow!)
            LayoutBuilder(
              builder: (context, constraints) {
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: constraints.maxWidth > 700 ? 3 : 2, // 3 columns on tablets
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.15,
                  children: [
                    _featureBox(Icons.eco_rounded, "100% Fresh", Colors.green.shade50),
                    _featureBox(Icons.currency_rupee_rounded, "Best Price ", Colors.blue.shade50),
                    _featureBox(Icons.phone_android_rounded, "Farmer Contact", Colors.orange.shade50),
                    _featureBox(Icons.verified_user_rounded, "Local Farmers", Colors.purple.shade50),
                    _featureBox(Icons.flash_on_rounded, "Updates", Colors.red.shade50),
                    _featureBox(Icons.shield_rounded, "No Hidden Charges", Colors.teal.shade50),
                  ],
                );
              },
            ),

            const SizedBox(height: 50),

            // Made in India Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  Icon(Icons.favorite, size: 48, color: Colors.green[700]),
                  const SizedBox(height: 16),
                  const Text(
                    "Made with Love in India",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Empowering Indian farmers & delivering fresh food to every home.\n"
                    "Supporting rural economy, one harvest at a time.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.6),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Footer
            Column(
              children: [
                Text(
                  "Version 1.0.0",
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  "© 2025 AgriConnect • All Rights Reserved",
                  style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Thank you for your feedback!")),
                    );
                  },
                  icon: const Icon(Icons.email_outlined, color: Colors.green),
                  label: const Text("Send Feedback", style: TextStyle(color: Colors.green)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Safe Card (prevents overflow)
  Widget _buildSectionCard({required String title, required IconData icon, required String content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 32, color: Colors.green),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            content,
            style: const TextStyle(fontSize: 15.5, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  // Safe Feature Box (prevents overflow)
  Widget _featureBox(IconData icon, String title, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade200, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 42, color: Colors.green[700]),
          const SizedBox(height: 12),
          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}