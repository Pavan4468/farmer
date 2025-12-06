// nutrition_page.dart
import 'package:flutter/material.dart';

class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Nutrition'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _nutritionCard(
              crop: "Tomato",
              benefits: "Rich in Vitamin C, Potassium & Lycopene\nHelps improve skin health & immunity",
              color: Colors.red.shade50,
              icon: Icons.local_florist,
            ),
            _nutritionCard(
              crop: "Wheat",
              benefits: "Excellent source of Fiber & B-Vitamins\nSupports digestion & energy levels",
              color: Colors.amber.shade50,
              icon: Icons.grass,
            ),
            _nutritionCard(
              crop: "Rice",
              benefits: "Primary source of carbohydrates\nProvides instant energy & easy to digest",
              color: Colors.brown.shade50,
              icon: Icons.rice_bowl,
            ),
            _nutritionCard(
              crop: "Onion",
              benefits: "Contains Quercetin & Sulfur compounds\nBoosts immunity & heart health",
              color: Colors.purple.shade50,
              icon: Icons.circle,
            ),
            const SizedBox(height: 20),
            const Text(
              "Eat fresh, Stay healthy!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nutritionCard({required String crop, required String benefits, required Color color, required IconData icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 28, backgroundColor: Colors.green.shade100, child: Icon(icon, size: 32, color: Colors.green)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(crop, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 6),
                Text(benefits, style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}