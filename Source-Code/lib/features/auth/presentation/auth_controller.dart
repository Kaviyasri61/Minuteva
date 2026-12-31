import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class AuthController extends ChangeNotifier {
  static const String _userStorageKey = 'minuteva_current_user_v1';

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isSecretary => _currentUser?.isSecretary ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_userStorageKey);
      if (raw != null && raw.isNotEmpty) {
        _currentUser = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to restore session: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
    UserRole role = UserRole.secretary,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    try {
      final nameFromEmail = email.split('@').first;
      final user = AppUser(
        uid: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: nameFromEmail.isEmpty ? 'Community Member' : nameFromEmail,
        email: email.trim(),
        communityName: 'Oakwood Community Association',
        role: role,
      );
      await _persistUser(user);
      _currentUser = user;
      return true;
    } catch (e) {
      _errorMessage = 'Sign-in failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String communityName,
    required UserRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    try {
      final user = AppUser(
        uid: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: email.trim(),
        communityName: communityName.trim(),
        role: role,
      );
      await _persistUser(user);
      _currentUser = user;
      return true;
    } catch (e) {
      _errorMessage = 'Could not create account. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _isLoading = false;
    notifyListeners();
    return email.contains('@');
  }

  Future<void> updateProfile({
    required String name,
    required String communityName,
  }) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      name: name.trim(),
      communityName: communityName.trim(),
    );
    await _persistUser(updated);
    _currentUser = updated;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userStorageKey);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _persistUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userStorageKey, jsonEncode(user.toJson()));
  }
}
