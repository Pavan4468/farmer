// providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;

  UserModel({required this.uid, required this.name, required this.email, required this.role});
}

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  AuthProvider() {
    init();
  }

  Future<void> init() async {
    _auth.authStateChanges().listen((User? fbUser) async {
      if (fbUser == null) {
        _user = null;
      } else {
        await _loadUserData(fbUser.uid);
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      _user = UserModel(
        uid: uid,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        role: data['role'] ?? 'customer',
      );
    }
    notifyListeners();
  }

  Future<void> signup(String name, String email, String password, String role) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _loadUserData(cred.user!.uid);
  }

  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _loadUserData(cred.user!.uid);
  }

  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }
}