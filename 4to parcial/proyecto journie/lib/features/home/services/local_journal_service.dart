import 'package:journie/core/database/database_helper.dart';
import 'package:journie/core/storage/local_storage_services.dart';
import 'package:journie/features/home/models/journal_entry.dart';

class LocalJournalService {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  final LocalStorageService _storage = LocalStorageService();

  Future<String> _requireUserId() async {
    final userId = await _storage.getCurrentUserId();

    if (userId == null || userId.isEmpty) {
      throw Exception('No hay una sesión iniciada.');
    }

    return userId;
  }

  Future<List<JournalEntry>> getEntries() async {
    final db = await _databaseHelper.database;
    final userId = await _requireUserId();

    final result = await db.query(
      'journal_entries',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );

    return result.map((item) => JournalEntry.fromMap(item)).toList();
  }

  Future<int> insertEntry(JournalEntry entry) async {
    final db = await _databaseHelper.database;
    final userId = await _requireUserId();

    return db.insert(
      'journal_entries',
      {
        ...entry.toMap(),
        'user_id': userId,
      },
    );
  }

  Future<int> updateEntry(JournalEntry entry) async {
    final db = await _databaseHelper.database;
    final userId = await _requireUserId();

    return db.update(
      'journal_entries',
      entry.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [entry.id, userId],
    );
  }

  Future<int> deleteEntry(String id) async {
    final db = await _databaseHelper.database;
    final userId = await _requireUserId();

    return db.delete(
      'journal_entries',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
