import 'package:flutter/material.dart';
import '../models/crop.dart';

class CropProvider with ChangeNotifier {
  final List<Crop> _crops = [];

  List<Crop> get crops => List.unmodifiable(_crops);

  void addCrop(Crop crop) {
    _crops.add(crop);
    notifyListeners();
  }

  List<Crop> getByFarmer(String farmerId) => _crops.where((c) => c.farmerId == farmerId).toList();
}