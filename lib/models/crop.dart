import 'package:cloud_firestore/cloud_firestore.dart';

class Crop {
  final String id;
  final String farmerId;
  final String farmerName;
  final String farmerContact;
  final String name;
  final double price;
  final String location;
  final String imagePath; // This is now a URL string

  Crop({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.farmerContact,
    required this.name,
    required this.price,
    required this.location,
    required this.imagePath,
  });

  // Convert Crop object → Map (for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'farmerContact': farmerContact,
      'name': name,
      'price': price,
      'location': location,
      'imagePath': imagePath,
      'timestamp': FieldValue.serverTimestamp(), // optional: for sorting
    };
  }

  // Convert Firestore document → Crop object
  factory Crop.fromMap(Map<String, dynamic> map, String documentId) {
    return Crop(
      id: documentId,
      farmerId: map['farmerId'] as String,
      farmerName: map['farmerName'] as String,
      farmerContact: map['farmerContact'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      location: map['location'] as String,
      imagePath: map['imagePath'] as String,
    );
  }

  // Optional: for debugging or listing
  @override
  String toString() {
    return 'Crop{name: $name, price: $price, location: $location}';
  }
}