import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:3000/api';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3000/api';
    } catch (_) {}
    return 'http://localhost:3000/api';
  }
  final AuthService _authService;

  ApiService(this._authService);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_authService.token != null)
          'Authorization': 'Bearer ${_authService.token}',
      };

  Future<List<dynamic>> getRecipes({String? category, String? search}) async {
    String queryStr = '';
    if (category != null && category.isNotEmpty) {
      queryStr += 'category=$category';
    }
    if (search != null && search.isNotEmpty) {
      if (queryStr.isNotEmpty) queryStr += '&';
      queryStr += 'search=$search';
    }
    
    final uri = queryStr.isNotEmpty
        ? Uri.parse('$_baseUrl/recipes?$queryStr')
        : Uri.parse('$_baseUrl/recipes');
        
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load recipes');
  }

  Future<Map<String, dynamic>> getRecipeDetail(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/recipes/$id'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load recipe detail');
  }

  Future<List<dynamic>> getFavorites() async {
    final response = await http.get(Uri.parse('$_baseUrl/favorites'), headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  }

  Future<bool> toggleFavorite(String recipeId, bool isFavorite) async {
    if (isFavorite) {
      final response = await http.delete(Uri.parse('$_baseUrl/favorites/$recipeId'), headers: _headers);
      return response.statusCode == 200;
    } else {
      final response = await http.post(Uri.parse('$_baseUrl/favorites/$recipeId'), headers: _headers);
      return response.statusCode == 200;
    }
  }

  Future<bool> createRecipe(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/recipes'),
      headers: _headers,
      body: jsonEncode(data),
    );
    return response.statusCode == 201;
  }
}
