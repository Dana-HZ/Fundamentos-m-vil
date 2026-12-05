import 'package:sqflite/sqflite.dart';

import 'package:journie/core/database/database_helper.dart';
import 'package:journie/core/storage/local_storage_services.dart';

class AuthService {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  final LocalStorageService _storage = LocalStorageService();

  /*Future<void> _importLegacyUsers(Database db) async {
    final oldUsers = await _storage.getLegacyUsers();

    if (oldUsers.isEmpty) return;

    for (final oldUser in oldUsers) {
      final name = (oldUser['name'] ?? '').toString().trim();
      final lastName =
          (oldUser['lastName'] ?? oldUser['last_name'] ?? '').toString();
      final email = (oldUser['email'] ?? '').toString().trim().toLowerCase();
      final password = (oldUser['password'] ?? '').toString();

      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        continue;
      }

      await db.insert(
        'users',
        {
          'id': DateTime.now().microsecondsSinceEpoch.toString(),
          'name': name,
          'last_name': lastName,
          'email': email,
          'password': password,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    //await _storage.clearLegacyUsers();
  }*/

  Future<bool> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final db = await _databaseHelper.database;

    //await _importLegacyUsers(db);

    final userId = DateTime.now().microsecondsSinceEpoch.toString();

    try {
      await db.insert('users', {
        'id': userId,
        'name': name.trim(),
        'last_name': lastName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      });

      return true;
    } on DatabaseException {
      return false;
    }
  }

  Future<bool> login(String identifier, String password) async {
    final db = await _databaseHelper.database;

    //await _importLegacyUsers(db);

    final value = identifier.trim().toLowerCase();

    final users = await db.query(
      'users',
      where: '(LOWER(email) = ? OR LOWER(name) = ?) AND password = ?',
      whereArgs: [value, value, password],
      limit: 1,
    );

    if (users.isEmpty) return false;

    final user = users.first;

    await _storage.saveSession(user['id'] as String);

    return true;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final userId = await _storage.getCurrentUserId();

    if (userId == null) return null;

    final db = await _databaseHelper.database;

    final users = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (users.isEmpty) return null;

    return users.first;
  }

  Future<void> updateCurrentUser(
    Map<String, dynamic> user,
  ) async {
    final userId = await _storage.getCurrentUserId();

    if (userId == null) return;

    final db = await _databaseHelper.database;

    final values = <String, dynamic>{
      'name': user['name'],
      'last_name': user['lastName'] ?? user['last_name'],
      'email': user['email'],
    };

    if (user['password'] != null &&
        user['password'].toString().isNotEmpty) {
      values['password'] = user['password'];
    }

    await db.update(
      'users',
      values,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> logout() async {
    await _storage.clearSession();
  }
}