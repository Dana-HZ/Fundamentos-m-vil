
import 'package:journie/core/database/database_helper.dart';
import 'package:journie/features/home/models/journal_entry.dart';

class LocalJournalService {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<List<JournalEntry>> getEntries() async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'journal_entries',
      orderBy: 'date DESC',
    );

    return result.map((item) => JournalEntry.fromMap(item)).toList();
  }

  Future<int> insertEntry(JournalEntry entry) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      'journal_entries',
      entry.toMap(),
    );
  }

  Future<int> updateEntry(JournalEntry entry) async {
    final db = await _databaseHelper.database;

    return await db.update(
      'journal_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> deleteEntry(String id) async {
    final db = await _databaseHelper.database;

    return await db.delete(
      'journal_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
