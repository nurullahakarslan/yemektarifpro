import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

import 'dart:io' show Platform;

class AuthService extends ChangeNotifier {
  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:3000/api/auth';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3000/api/auth';
    } catch (_) {}
    return 'http://localhost:3000/api/auth';
  }

  final SharedPreferences _prefs;

  AuthService(this._prefs);

  bool get isAuthenticated => token != null;

  String? get token => _prefs.getString('token');

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _prefs.setString('token', data['token']);
        await _prefs.setString('user', jsonEncode(data['user']));
        notifyListeners();
        return true;
      }
      print('Login failed: ${response.statusCode} - ${response.body}');
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      if (response.statusCode == 201) return await login(email, password);
      print('Register failed: ${response.statusCode} - ${response.body}');
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  Future<bool> updateProfile(String name, String email) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'email': email}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _prefs.setString('user', jsonEncode(data));
        notifyListeners();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _prefs.remove('token');
    await _prefs.remove('user');
    notifyListeners();
  }

  Map<String, dynamic>? get currentUser {
    final userStr = _prefs.getString('user');
    if (userStr != null) return jsonDecode(userStr);
    return null;
  }
}
