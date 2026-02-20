// main.dart - FINAL VERSION: Quantity buttons centered, no cutoff, beautiful UI
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'nutrition_page.dart';
import 'about_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farm Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const AuthPage(),
    );
  }
}

// ==================== AUTH PAGE ====================
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedRole;

  Future<void> _authAction() async {
    if (!isLogin && _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select your role first')));
      return;
    }

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        Map<String, dynamic> userData = {
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'role': _selectedRole,
          'createdAt': FieldValue.serverTimestamp(),
        };

        if (_selectedRole == 'farmer') {
          if (_phoneController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Farmer must provide phone number')));
            return;
          }
          userData['phone'] = _phoneController.text.trim();
        }

        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set(userData);
      }

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().split(']').last)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.agriculture, size: 80, color: Colors.green),
              const SizedBox(height: 16),
              Text('Farm Connect', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.green[800])),
              const SizedBox(height: 8),
              Text(isLogin ? 'Welcome back!' : 'Join as Farmer or Customer', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
              const SizedBox(height: 40),
              if (!isLogin) ...[
                const Text('Who are you?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _roleCard('Farmer', Icons.person, 'farmer'),
                    const SizedBox(width: 20),
                    _roleCard('Customer', Icons.shopping_basket, 'customer'),
                  ],
                ),
                const SizedBox(height: 30),
                TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Full Name', prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                const SizedBox(height: 16),
                if (_selectedRole == 'farmer')
                  TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                if (_selectedRole == 'farmer') const SizedBox(height: 16),
              ],
              TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'Email', prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 16),
              TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _authAction, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(isLogin ? 'Sign In' : 'Sign Up', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 20),
              TextButton(onPressed: () => setState(() { isLogin = !isLogin; _selectedRole = null; }), child: Text(isLogin ? "Don't have an account? Sign Up" : "Already have an account? Sign In", style: const TextStyle(fontSize: 16))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(String title, IconData icon, String role) {
    bool selected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        decoration: BoxDecoration(color: selected ? Colors.green : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: selected ? Colors.green : Colors.grey.shade300), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 4))]),
        child: Column(children: [Icon(icon, size: 40, color: selected ? Colors.white : Colors.green), const SizedBox(height: 10), Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: selected ? Colors.white : Colors.black87))]),
      ),
    );
  }
}

// ==================== HOME PAGE WITH NAV ====================
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String? role;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      setState(() => role = doc['role']);
    }
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    if (role == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final List<Widget> farmerPages = [const FarmerHomePage(), const AddCropPage(), const NutritionPage(), const AboutPage()];
    final List<Widget> customerPages = [const ShopPage(), const CartPage(), const NutritionPage(), const AboutPage()];
    final pages = role == 'farmer' ? farmerPages : customerPages;

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: role == 'farmer'
            ? const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'My Crops'),
                BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Add Crop'),
                BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Nutrition'),
                BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'About'),
              ]
            : const [
                BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Shop'),
                BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
                BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Nutrition'),
                BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'About'),
              ],
      ),
    );
  }
}

// ==================== FARMER PAGES ====================
class FarmerHomePage extends StatelessWidget {
  const FarmerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('My Crops')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('crops').where('farmerId', isEqualTo: userId).orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final crops = snapshot.data!.docs;
          if (crops.isEmpty) return const Center(child: Text('No crops added yet.\nTap + to add one!', textAlign: TextAlign.center));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: crops.length,
            itemBuilder: (context, index) {
              final data = crops[index].data() as Map<String, dynamic>;
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: CachedNetworkImage(imageUrl: data['imageUrl'], width: 70, height: 70, fit: BoxFit.cover, placeholder: (_, __) => Container(color: Colors.grey[300]))),
                  title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('₹${data['price']}/kg', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                    Text('Available: ${data['stock']} kg'),
                    Text(data['description'], maxLines: 2, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AddCropPage extends StatefulWidget {
  const AddCropPage({super.key});
  @override
  State<AddCropPage> createState() => _AddCropPageState();
}

class _AddCropPageState extends State<AddCropPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _imageUrl = TextEditingController();

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance.collection('crops').add({
        'name': _name.text.trim(),
        'description': _desc.text.trim(),
        'price': double.parse(_price.text),
        'stock': int.parse(_stock.text),
        'imageUrl': _imageUrl.text.trim(),
        'farmerId': FirebaseAuth.instance.currentUser!.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Crop added successfully!'), backgroundColor: Colors.green));
      _formKey.currentState!.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Crop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _name, decoration: InputDecoration(labelText: 'Crop Name', prefixIcon: const Icon(Icons.eco), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _desc, maxLines: 3, decoration: InputDecoration(labelText: 'Description', prefixIcon: const Icon(Icons.description), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _price, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Price per kg (₹)', prefixIcon: const Icon(Icons.attach_money), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _stock, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Stock (kg)', prefixIcon: const Icon(Icons.inventory), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _imageUrl, decoration: InputDecoration(labelText: 'Image URL', prefixIcon: const Icon(Icons.image), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Add Crop', style: TextStyle(fontSize: 18)))),
          ]),
        ),
      ),
    );
  }
}

// ==================== SHOP PAGE - QUANTITY CENTERED & NO CUTOFF ====================
class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fresh from Farm')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('crops').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final crops = snapshot.data!.docs;
          if (crops.isEmpty) return const Center(child: Text('No crops available yet'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: crops.length,
            itemBuilder: (context, index) => _CropItemCard(cropDoc: crops[index]),
          );
        },
      ),
    );
  }
}

class _CropItemCard extends StatefulWidget {
  final QueryDocumentSnapshot cropDoc;
  const _CropItemCard({required this.cropDoc});

  @override
  State<_CropItemCard> createState() => _CropItemCardState();
}

class _CropItemCardState extends State<_CropItemCard> {
  int quantity = 1;

  Future<void> _addToCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = widget.cropDoc.data() as Map<String, dynamic>;
    final cropId = widget.cropDoc.id;

    List<String> cartJson = prefs.getStringList('cart') ?? [];

    Map<String, dynamic> cartItem = {
      'cropId': cropId,
      'cropName': data['name'],
      'price': data['price'],
      'imageUrl': data['imageUrl'],
      'quantity': quantity,
    };

    bool found = false;
    for (int i = 0; i < cartJson.length; i++) {
      Map<String, dynamic> item = json.decode(cartJson[i]);
      if (item['cropId'] == cropId) {
        item['quantity'] += quantity;
        cartJson[i] = json.encode(item);
        found = true;
        break;
      }
    }

    if (!found) cartJson.add(json.encode(cartItem));

    await prefs.setStringList('cart', cartJson);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $quantity kg of ${data['name']} to cart!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.cropDoc.data() as Map<String, dynamic>;
    final int stock = data['stock'] ?? 0;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: data['imageUrl'],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: Colors.grey[300]),
                    errorWidget: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.error)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(data['description'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 10),
                      Text('₹${data['price']}/kg', style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Available: $stock kg', style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // QUANTITY SELECTOR - NOW PERFECTLY CENTERED
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 22),
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      padding: EdgeInsets.zero,
                      onPressed: quantity <= 1 ? null : () => setState(() => quantity--),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 22),
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      padding: EdgeInsets.zero,
                      onPressed: quantity >= stock ? null : () => setState(() => quantity++),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // ADD TO CART BUTTON - FULL WIDTH & CENTERED
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addToCart,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== CART PAGE ====================
class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> cartItems = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getStringList('cart') ?? [];
    setState(() {
      cartItems = cartJson.map((e) => json.decode(e) as Map<String, dynamic>).toList();
    });
  }

  Future<void> _removeItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cartJson = prefs.getStringList('cart') ?? [];
    cartJson.removeAt(index);
    await prefs.setStringList('cart', cartJson);
    _loadCart();
  }

  double get totalAmount {
    double total = 0;
    for (var item in cartItems) {
      total += (item['price'] as num) * (item['quantity'] as num);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your cart is empty', style: TextStyle(fontSize: 18)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final num itemTotal = (item['price'] as num) * (item['quantity'] as num);
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: CachedNetworkImage(imageUrl: item['imageUrl'], width: 60, height: 60, fit: BoxFit.cover)),
                          title: Text(item['cropName'], style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('₹${item['price']} × ${item['quantity']} kg = ₹${itemTotal.toStringAsFixed(2)}'),
                          trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _removeItem(index)),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total Amount', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('₹${totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                      ]),
                      const SizedBox(height: 16),
                      SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: cartItems.isEmpty ? null : () => _showCheckoutDialog(context), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Proceed to Checkout', style: TextStyle(fontSize: 18)))),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    final _addressController = TextEditingController();
    final _cityController = TextEditingController();
    final _pincodeController = TextEditingController();
    final _phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delivery Details'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Full Address'), maxLines: 3),
            const SizedBox(height: 10),
            TextField(controller: _cityController, decoration: const InputDecoration(labelText: 'City')),
            const SizedBox(height: 10),
            TextField(controller: _pincodeController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pincode')),
            const SizedBox(height: 10),
            TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_addressController.text.trim().isEmpty || _cityController.text.trim().isEmpty || _pincodeController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                return;
              }

              await FirebaseFirestore.instance.collection('orders').add({
                'userId': FirebaseAuth.instance.currentUser!.uid,
                'totalAmount': totalAmount,
                'status': 'pending',
                'address': _addressController.text.trim(),
                'city': _cityController.text.trim(),
                'pincode': _pincodeController.text.trim(),
                'phone': _phoneController.text.trim(),
                'orderedAt': FieldValue.serverTimestamp(),
                'items': cartItems,
              });

              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('cart');

              Navigator.pop(ctx);
              setState(() => cartItems.clear());
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully!'), backgroundColor: Colors.green));
            },
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }
}