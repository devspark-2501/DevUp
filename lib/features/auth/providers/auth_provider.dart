import 'dart:async';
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

    final decoded = jsonDecode(response.body);
    final data =
    decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final token = (data['token'] as String?) ?? '';
      final rawUser = data['user'];
      final user = rawUser is Map
          ? Map<String, dynamic>.from(rawUser)
          : <String, dynamic>{};
      return AuthResult(token: token, user: user);
    }

    throw Exception((data['error'] as String?) ?? 'Login failed');
  }

  Future<AuthResult> register({
    required String name,
    required String emailOrPhone,
    required String password,
    String? username,
  }) async {
    final payload = <String, dynamic>{
      'name': name,
      'emailOrPhone': emailOrPhone,
      'password': password,
    };
    if (username != null && username.trim().isNotEmpty) {
      payload['username'] = username.trim().toLowerCase().replaceAll('@', '');
    }

    final response = await http.post(
      Uri.parse(ApiConstants.registerUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    final decoded = jsonDecode(response.body);
    final data =
    decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final token = (data['token'] as String?) ?? '';
      final rawUser = data['user'];
      final user = rawUser is Map
          ? Map<String, dynamic>.from(rawUser)
          : <String, dynamic>{};
      return AuthResult(token: token, user: user);
    }

    throw Exception((data['error'] as String?) ?? 'Registration failed');
  }

  Future<dynamic> checkUsername(String username) async {
    final clean = username.trim().toLowerCase().replaceAll('@', '');
    final uri = Uri.parse('${ApiConstants.baseUrl}/users/check-username')
        .replace(queryParameters: {'username': clean});
    final response = await http.get(uri);

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return {'available': false, 'message': 'Unable to check username'};
  }

  Future<List<dynamic>> searchUsers(String query) async {
    final clean = query.trim().replaceAll('@', '');
    final uri = Uri.parse('${ApiConstants.baseUrl}/users')
        .replace(queryParameters: clean.isEmpty ? null : {'search': clean});
    final response = await http.get(uri);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['users'] is List) {
        return decoded['users'] as List<dynamic>;
      }
    }
    return [];
  }
}