import 'package:flutter/material.dart';
import 'auth_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.agriculture, size: 120, color: Colors.green),
            const SizedBox(height: 20),
            const Text('Farmer Connect', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 60),
            _roleButton(context, 'Farmer', Icons.person, Colors.green.shade700),
            const SizedBox(height: 20),
            _roleButton(context, 'Customer', Icons.shopping_cart, Colors.green.shade600),
          ],
        ),
      ),
    );
  }

  Widget _roleButton(BuildContext ctx, String role, IconData icon, Color color) {
    return ElevatedButton.icon(
      onPressed: () => Navigator.pushReplacement(
        ctx,
        MaterialPageRoute(builder: (_) => AuthScreen(role: role.toLowerCase())),
      ),
      icon: Icon(icon, color: Colors.white),
      label: Text(role, style: const TextStyle(fontSize: 18)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}