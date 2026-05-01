import "package:flutter/foundation.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "dart:convert";
import "package:shared_preferences/shared_preferences.dart";

import "../models/app_user.dart";

class AuthProvider extends ChangeNotifier {
  static const String _sessionKey = "session_user_v1";
  AppUser? _user;
  bool _isLoading = true;
  String? _errorMessage;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_sessionKey);
    if (raw != null && raw.isNotEmpty) {
      final Map<String, dynamic> parsed = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      _user = AppUser.fromMap(parsed);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> loginOrRegister({
    required String fullName,
    required String email,
    required String phone,
    required String groupOrClass,
    required UserRole role,
    required bool usePassword,
    required String password,
  }) async {
    _errorMessage = null;
    final String idSource = phone.trim().isNotEmpty ? phone : email.trim();
    final String id = idSource.toLowerCase().replaceAll(" ", "_");
    try {
      final DocumentReference<Map<String, dynamic>> userRef =
          FirebaseFirestore.instance.collection("users").doc(id);
      final DocumentSnapshot<Map<String, dynamic>> snap = await userRef.get();
      if (snap.exists) {
        final Map<String, dynamic> existing = snap.data()!;
        final bool hasPassword = existing["hasPassword"] as bool? ?? false;
        final String savedPassword = existing["password"] as String? ?? "";
        if (hasPassword && savedPassword != password) {
          _errorMessage = "Parol noto'g'ri";
          notifyListeners();
          return false;
        }
        _user = AppUser.fromMap(existing);
      } else {
        final AppUser fresh = AppUser(
          id: id,
          fullName: fullName.trim(),
          role: role,
          email: email.trim(),
          phone: phone.trim(),
          groupOrClass: groupOrClass.trim(),
          hasPassword: usePassword,
        );
        await userRef.set(<String, dynamic>{
          ...fresh.toMap(),
          "password": usePassword ? password : "",
          "createdAt": FieldValue.serverTimestamp(),
        });
        _user = fresh;
      }
      await _persistSession();
      notifyListeners();
      return true;
    } catch (_) {
      // Fallback local session when Firestore is unavailable.
      _user = AppUser(
        id: id,
        fullName: fullName.trim(),
        role: role,
        email: email.trim(),
        phone: phone.trim(),
        groupOrClass: groupOrClass.trim(),
        hasPassword: usePassword,
      );
      await _persistSession();
      notifyListeners();
      return true;
    }
  }

  Future<void> _persistSession() async {
    if (_user == null) return;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(_user!.toMap()));
  }

  Future<void> logout() async {
    _user = null;
    _errorMessage = null;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }

  Future<void> updateLocalProfile({
    required String fullName,
    required String email,
    required String phone,
    required String groupOrClass,
  }) async {
    final AppUser? existing = _user;
    if (existing == null) return;
    _user = AppUser(
      id: existing.id,
      fullName: fullName,
      role: existing.role,
      email: email,
      phone: phone,
      groupOrClass: groupOrClass,
      hasPassword: existing.hasPassword,
    );
    await _persistSession();
    notifyListeners();
  }
}
