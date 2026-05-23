import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _user;
  UserModel? _userData;
  bool _loading = false;
  String? _error;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _userDataSubscription;

  User? get user => _user;
  UserModel? get userData => _userData;
  bool get isAuthenticated => _user != null;
  bool get loading => _loading;
  String? get error => _error;
  String? get userEmail => _user?.email;
  String get displayName => _user?.displayName ?? _userData?.fullName ?? '';

  AuthProvider() {
    _authSubscription = _authService.authStateChanges.listen((User? user) {
      _user = user;
      _userDataSubscription?.cancel();
      _userDataSubscription = null;

      if (user != null) {
        _userDataSubscription = _firestoreService.getUserData(user.uid).listen((
          userData,
        ) {
          _userData = userData;
          notifyListeners();
        });
      } else {
        _userData = null;
        notifyListeners();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _userDataSubscription?.cancel();
    super.dispose();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signIn(email, password);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.register(email, password);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String locationState,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.updateProfile(
        fullName: fullName,
        phoneNumber: phoneNumber,
        locationState: locationState,
      );

      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        _user = currentUser;
      }

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _userData = null;
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
