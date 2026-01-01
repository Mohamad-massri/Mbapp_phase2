import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider with ChangeNotifier {
  final _storage = FlutterSecureStorage();
  bool _isLoggedIn = false;
  int? _userId;

  bool get isLoggedIn => _isLoggedIn;
  int? get userId => _userId;

  Future<void> checkLoginStatus() async {
    String? userIdStr = await _storage.read(key: 'userId');
    if (userIdStr != null) {
      _userId = int.parse(userIdStr);
      _isLoggedIn = true;
      notifyListeners();
    }
  }

  Future<String?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(
          'http://localhost:5000/api/login',
        ), // Change to http://10.0.2.2:5000 if on emulator, or your IP for device
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );
      print(
        'Login response: ${response.body}',
      ); // Debug: Check console for this
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _userId = data['userId'];
        _isLoggedIn = true;
        await _storage.write(key: 'userId', value: _userId.toString());
        notifyListeners();
        return null; // Success
      } else {
        return json.decode(response.body)['message'] ?? 'Login failed';
      }
    } catch (e) {
      print('Login error: $e'); // Debug: Check console for this
      return 'Network error: Check backend and connection';
    }
  }

  Future<String?> signup(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(
          'http://localhost:5000/api/signup',
        ), // Change to http://10.0.2.2:5000 if on emulator, or your IP for device
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );
      print(
        'Signup response: ${response.body}',
      ); // Debug: Check console for this
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _userId = data['userId'];
        _isLoggedIn = true;
        await _storage.write(key: 'userId', value: _userId.toString());
        notifyListeners();
        return null; // Success
      } else {
        return json.decode(response.body)['message'] ?? 'Signup failed';
      }
    } catch (e) {
      print('Signup error: $e'); // Debug: Check console for this
      return 'Network error: Check backend and connection';
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userId = null;
    await _storage.delete(key: 'userId');
    notifyListeners();
  }
}
