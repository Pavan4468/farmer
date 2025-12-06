import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmer Crop Upload',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: const FarmerDashboard(),
    );
  }
}

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  final _formKey = GlobalKey<FormState>();

  String _cropName = '';
  String _location = '';
  String _farmerName = 'Ram Singh';          // Change as you wish
  String _contact = '+919876543210';         // Change as you wish
  String _imageUrl = '';
  double _price = 0.0;
  bool _uploading = false;

  Future<void> _uploadCrop() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields correctly')),
      );
      return;
    }

    _formKey.currentState!.save();
    setState(() => _uploading = true);

    try {
      final cropId = const Uuid().v4();

      final cropData = {
        'id': cropId,
        'farmerName': _farmerName,
        'farmerContact': _contact,
        'name': _cropName,
        'price': _price,
        'location': _location,
        'imageUrl': _imageUrl.trim(),
        'uploadedAt': FieldValue.serverTimestamp(),
      };

      // Save directly to Firestore
      await FirebaseFirestore.instance
          .collection('crops')
          .doc(cropId)
          .set(cropData);

      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _cropName = '';
        _location = '';
        _imageUrl = '';
        _price = 0.0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crop uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Crop'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                'Upload New Crop',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(height: 20),

              // Farmer Name (display only, or make editable if you want)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.green),
                  title: Text('Farmer: $_farmerName'),
                  subtitle: Text('Contact: $_contact'),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Crop Name *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.eco),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                onSaved: (v) => _cropName = v!.trim(),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Price per kg (₹) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Required';
                  if (double.tryParse(v.trim()) == null) return 'Enter valid number';
                  return null;
                },
                onSaved: (v) => _price = double.parse(v!.trim()),
              ),
              const SizedBox(height: 12),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Location / Village *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                onSaved: (v) => _location = v!.trim(),
              ),
              const SizedBox(height: 16),

              // Image URL Field with help button
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Image URL *',
                  hintText: 'https://i.imgur.com/ABC123.jpg',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.link),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.help_outline, color: Colors.green),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("How to get image URL?"),
                          content: const Text(
                            "1. Go to https://imgur.com or https://postimg.cc\n"
                            "2. Upload your photo\n"
                            "3. Right-click → Copy Image Address / Direct Link\n"
                            "4. Paste here\n\n"
                            "Google search links will NOT work!",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("OK"),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Image URL is required';
                  }
                  final url = value.trim();
                  if (!url.startsWith('http')) {
                    return 'Must start with http:// or https://';
                  }
                  if (url.contains('google') || url.contains('gstatic')) {
                    return 'Google links don\'t work! Use imgur/postimg';
                  }
                  return null;
                },
                onChanged: (v) => setState(() => _imageUrl = v.trim()),
                onSaved: (v) => _imageUrl = v!.trim(),
              ),
              const SizedBox(height: 16),

              // Live image preview
              if (_imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: _imageUrl,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 240,
                      color: Colors.grey[200],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 240,
                      color: Colors.red[50],
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 60, color: Colors.red),
                            SizedBox(height: 8),
                            Text("Invalid image URL", style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 30),

              // Upload Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _uploading ? null : _uploadCrop,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _uploading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white)),
                            SizedBox(width: 16),
                            Text("Uploading...", style: TextStyle(fontSize: 18, color: Colors.white)),
                          ],
                        )
                      : const Text("Upload Crop", style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}