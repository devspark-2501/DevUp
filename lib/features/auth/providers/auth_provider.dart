import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';

class AuthResult {
  final String token;
  final Map<String, dynamic> user;

  AuthResult({required this.token, required this.user});
}

class AuthService {
  Future<AuthResult> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'emailOrPhone': emailOrPhone,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthResult(
        token: data['token'] as String,
        user: Map<String, dynamic>.from(data['user'] as Map),
      );
    }
    throw Exception(data['error'] ?? 'Login failed');
  }

  Future<AuthResult> register({
    required String name,
    required String emailOrPhone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.registerUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'emailOrPhone': emailOrPhone,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthResult(
        token: data['token'] as String,
        user: Map<String, dynamic>.from(data['user'] as Map),
      );
    }
    throw Exception(data['error'] ?? 'Registration failed');
  }
}