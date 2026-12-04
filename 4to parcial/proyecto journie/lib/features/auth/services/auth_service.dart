
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:journie/core/constants/api_constants.dart';
import 'package:journie/core/storage/local_storage_services.dart';

class AuthService {
  final LocalStorageService _storage = LocalStorageService();

  Future<bool> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final user = {
      'name': name,
      'lastName': lastName,
      'email': email,
      'password': password,
    };

    return await _storage.registerUser(user);
  }

  Future<bool> login(String identifier, String password) async {
    try {
      final localUser = await _storage.loginLocalUser(
        identifier.trim(),
        password,
      );

      if (localUser != null) {
        await _storage.saveSession(
          token: 'local_${DateTime.now().millisecondsSinceEpoch}',
          user: {
            'name': localUser['name'],
            'lastName': localUser['lastName'],
            'email': localUser['email'],
          },
        );

        return true;
      }

      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': identifier.trim(),
          'password': password,
          'expiresInMins': 60,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        await _storage.saveSession(
          token: data['accessToken'],
          user: {
            'name': data['firstName'] ?? identifier,
            'lastName': data['lastName'] ?? '',
            'email': data['email'] ?? identifier,
          },
        );

        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    return await _storage.getCurrentUser();
  }

  Future<void> updateCurrentUser(
    Map<String, dynamic> user,
  ) async {
    await _storage.updateCurrentUser(user);
  }

  Future<void> logout() async {
    await _storage.clearSession();
  }
}
