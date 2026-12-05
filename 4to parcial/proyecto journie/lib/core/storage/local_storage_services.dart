import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _currentUserIdKey = 'current_user_id';

  // Claves antiguas: se conservan temporalmente para migrar las cuentas.
  static const String _legacyUsersKey = 'registered_users';

  Future<void> saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, userId);
  }

  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  Future<bool> hasSession() async {
    final userId = await getCurrentUserId();
    return userId != null && userId.isNotEmpty;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
  }

  Future<List<Map<String, dynamic>>> getLegacyUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_legacyUsersKey);

    if (usersJson == null) return [];

    try {
      final decoded = jsonDecode(usersJson) as List<dynamic>;

      return decoded
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearLegacyUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyUsersKey);
  }
}
