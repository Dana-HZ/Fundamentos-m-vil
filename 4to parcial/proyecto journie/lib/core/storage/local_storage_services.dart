
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'current_user';

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<bool> registerUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();

    final usersJson = prefs.getString(_usersKey);
    final List<dynamic> users =
        usersJson == null ? [] : jsonDecode(usersJson);

    final email = user['email'].toString().toLowerCase();

    final exists = users.any(
      (item) => item['email'].toString().toLowerCase() == email,
    );

    if (exists) return false;

    users.add(user);
    await prefs.setString(_usersKey, jsonEncode(users));

    return true;
  }

  Future<Map<String, dynamic>?> loginLocalUser(
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return null;

    final List<dynamic> users = jsonDecode(usersJson);

    for (final item in users) {
      final user = Map<String, dynamic>.from(item);

      if (user['email'].toString().toLowerCase() ==
              email.toLowerCase() &&
          user['password'] == password) {
        return user;
      }
    }

    return null;
  }

  Future<void> saveCurrentUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_currentUserKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    final userJson = prefs.getString(_currentUserKey);
    if (userJson == null) return null;

    return Map<String, dynamic>.from(jsonDecode(userJson));
  }

  Future<void> updateCurrentUser(Map<String, dynamic> user) async {
    await saveCurrentUser(user);
  }

  Future<void> saveSession({
    required String token,
    required Map<String, dynamic> user,
  }) async {
    await saveToken(token);
    await saveCurrentUser(user);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_currentUserKey);
  }
}
