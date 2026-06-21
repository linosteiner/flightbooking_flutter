import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final String baseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:8080'
      : 'http://localhost:8080';
  String? _token;
  String? _username;

  String? get currentUsername => _username;

  Future<bool> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['access_token'];
      _username = data['username'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', _token!);
      await prefs.setString('username', _username!);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _username = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Map<String, String> _authHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<List<dynamic>> searchFlights(Map<String, String> queryParams) async {
    final all = <dynamic>[];
    var page = 0;

    while (true) {
      final params = <String, String>{
        'size': '100',
        ...queryParams,
        'page': '$page',
      };
      final uri = Uri.parse(
        '$baseUrl/flights',
      ).replace(queryParameters: params);
      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Fehler beim Laden der Flüge');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final content = body['content'] as List<dynamic>;
      all.addAll(content);

      final isLast = body['last'] as bool? ?? true;
      if (isLast || content.isEmpty) break;
      page++;
    }

    return all;
  }

  Future<bool> bookFlight(int flightId) async {
    if (_username == null) return false;
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: _authHeaders(),
      body: jsonEncode({'flightId': flightId, 'username': _username}),
    );
    return response.statusCode == 201;
  }

  Future<List<dynamic>> getBookingHistory() async {
    if (_username == null) return [];
    final all = <dynamic>[];
    var page = 0;

    while (true) {
      final uri = Uri.parse(
        '$baseUrl/bookings/$_username',
      ).replace(queryParameters: {'size': '100', 'page': '$page'});
      final response = await http.get(uri, headers: _authHeaders());

      if (response.statusCode != 200) break;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final content = body['content'] as List<dynamic>;
      all.addAll(content);

      final isLast = body['last'] as bool? ?? true;
      if (isLast || content.isEmpty) break;
      page++;
    }

    return all;
  }
}

final apiService = ApiService();
