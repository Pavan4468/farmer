// screens/farmer_dashboard.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  final _formKey = GlobalKey<FormState>();

  String _cropName = '';
  String _location = '';
  double _price = 0.0;
  double _quantity = 0.0; // ← NEW: Quantity in kg
  String _imageUrl = '';
  bool _uploading = false;

  late String _farmerName;
  late String _contact;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _farmerName = user?.name ?? 'Farmer';
    _contact = '+91XXXXXXXXXX'; // You can enhance this later
  }

  Future<void> _uploadCrop() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _uploading = true);

    try {
      final cropId = const Uuid().v4();

      await FirebaseFirestore.instance.collection('crops').doc(cropId).set({
        'id': cropId,
        'farmerName': _farmerName,
        'farmerContact': _contact,
        'name': _cropName.trim(),
        'price': _price,
        'quantity': _quantity,
        'location': _location.trim(),
        'imageUrl': _imageUrl.trim(),
        'uploadedAt': FieldValue.serverTimestamp(),
      });

      _formKey.currentState!.reset();
      setState(() {
        _cropName = _location = _imageUrl = '';
        _price = _quantity = 0.0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crop uploaded successfully!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Crop'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text('Upload New Crop', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.green),
                  title: Text('Farmer: $_farmerName'),
                  subtitle: Text('Contact: $_contact'),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Crop Name *', border: OutlineInputBorder(), prefixIcon: Icon(Icons.eco)),
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                onSaved: (v) => _cropName = v!.trim(),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Price per kg (₹) *', border: OutlineInputBorder(), prefixIcon: Icon(Icons.currency_rupee)),
                keyboardType: TextInputType.number,
                validator: (v) => double.tryParse(v!.trim()) == null || double.parse(v.trim()) <= 0 ? 'Enter valid price' : null,
                onSaved: (v) => _price = double.parse(v!.trim()),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Available Quantity (kg) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                  hintText: 'e.g. 50, 100, 500',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final num = double.tryParse(v!.trim());
                  if (num == null || num <= 0) return 'Enter valid positive quantity';
                  return null;
                },
                onSaved: (v) => _quantity = double.parse(v!.trim()),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Location / Village *', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)),
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                onSaved: (v) => _location = v!.trim(),
              ),
              const SizedBox(height: 16),

              // Image URL + Preview (same as before)
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Image URL *',
                  hintText: 'https://...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
                keyboardType: TextInputType.url,
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Required';
                  if (!v.trim().startsWith('http')) return 'Invalid URL';
                  return null;
                },
                onChanged: (v) => setState(() => _imageUrl = v.trim()),
                onSaved: (v) => _imageUrl = v!.trim(),
              ),
              const SizedBox(height: 16),

              if (_imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: _imageUrl,
                    height: 240,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (_, __, ___) => const Icon(Icons.broken_image, size: 80, color: Colors.red),
                  ),
                ),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _uploading ? null : _uploadCrop,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _uploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Upload Crop', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}