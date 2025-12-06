import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  AppUser? _user;
  AppUser? get user => _user;

  Future<void> _saveUser(String email, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_role', role);
  }

  Future<void> login(String email, String password, String role) async {
    final user = AppUser(
      id: const Uuid().v4(),
      name: email.split('@').first,
      email: email,
      role: role,
    );
    _user = user;
    await _saveUser(email, role);
    notifyListeners();
  }

  Future<void> signup(String name, String email, String password, String role) async {
    await login(email, password, role);
  }

  Future<void> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final role = prefs.getString('user_role');
    if (email != null && role != null) {
      _user = AppUser(id: const Uuid().v4(), name: email.split('@').first, email: email, role: role);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    notifyListeners();
  }
}