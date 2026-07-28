import 'package:uuid/uuid.dart';
import '../../../../core/database/db_helper.dart';
import '../domain/models/applicant_model.dart';

class ApplicantsRepository {
  Future<List<Applicant>> getApplicants({String? query}) async {
    final db = await DbHelper.database;
    List<Map<String, dynamic>> maps;

    if (query != null && query.trim().isNotEmpty) {
      final sanitizedQuery = '%${query.trim()}%';
      maps = await db.query(
        'applicants',
        where: 'full_name LIKE ? OR passport_number LIKE ? OR nationality LIKE ? OR position LIKE ?',
        whereArgs: [sanitizedQuery, sanitizedQuery, sanitizedQuery, sanitizedQuery],
        orderBy: 'created_at DESC',
      );
    } else {
      maps = await db.query(
        'applicants',
        orderBy: 'created_at DESC',
      );
    }

    return maps.map((map) => Applicant.fromMap(map)).toList();
  }

  Future<Applicant?> getApplicantById(String id) async {
    final db = await DbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'applicants',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Applicant.fromMap(maps.first);
    }
    return null;
  }

  Future<void> saveApplicant(Applicant applicant) async {
    final db = await DbHelper.database;
    final existing = await getApplicantById(applicant.id);
    if (existing == null) {
      await db.insert('applicants', applicant.toMap());
    } else {
      await db.update(
        'applicants',
        applicant.toMap(),
        where: 'id = ?',
        whereArgs: [applicant.id],
      );
    }
  }

  Future<void> deleteApplicant(String id) async {
    final db = await DbHelper.database;
    await db.delete(
      'applicants',
      where: 'id = ?',
      whereArgs: [id],
    );
    // Also remove from recent files
    await db.delete(
      'recent_files',
      where: 'applicant_id = ?',
      whereArgs: [id],
    );
  }

  Future<Applicant> duplicateApplicant(Applicant applicant) async {
    final newId = const Uuid().v4();
    final duplicated = applicant.copyWith(
      id: newId,
      fullName: '${applicant.fullName} - Copy',
      passportNumber: '${applicant.passportNumber}-CP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await saveApplicant(duplicated);
    return duplicated;
  }
}
