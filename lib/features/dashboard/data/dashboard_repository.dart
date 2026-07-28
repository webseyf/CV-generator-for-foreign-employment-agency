import '../../../../core/database/db_helper.dart';
import '../domain/models/recent_file_model.dart';

class DashboardRepository {
  Future<int> getTotalApplicantsCount() async {
    final db = await DbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM applicants');
    if (result.isEmpty) return 0;
    return result.first.values.first as int? ?? 0;
  }

  Future<int> getTodayGeneratedCvsCount() async {
    final db = await DbHelper.database;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10); // YYYY-MM-DD
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM recent_files WHERE file_type = ? AND SUBSTR(generated_at, 1, 10) = ?',
      ['pdf', todayStr],
    );
    if (result.isEmpty) return 0;
    return result.first.values.first as int? ?? 0;
  }

  Future<List<RecentFile>> getRecentFiles({int limit = 5}) async {
    final db = await DbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recent_files',
      orderBy: 'generated_at DESC',
      limit: limit,
    );
    return maps.map((map) => RecentFile.fromMap(map)).toList();
  }

  Future<void> addRecentFile(RecentFile file) async {
    final db = await DbHelper.database;
    // Check if path already exists in recent files
    final existing = await db.query(
      'recent_files',
      where: 'file_path = ?',
      whereArgs: [file.filePath],
    );
    if (existing.isNotEmpty) {
      await db.update(
        'recent_files',
        file.toMap(),
        where: 'file_path = ?',
        whereArgs: [file.filePath],
      );
    } else {
      await db.insert('recent_files', file.toMap());
    }
  }
}
