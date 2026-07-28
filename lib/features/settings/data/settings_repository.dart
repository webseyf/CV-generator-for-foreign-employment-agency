import '../../../../core/database/db_helper.dart';
import '../domain/models/settings_model.dart';

class SettingsRepository {
  Future<AgencySettings> getSettings() async {
    final db = await DbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'agency_settings',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return AgencySettings.fromMap(maps.first);
    }
    // Fallback if empty (should not happen as we seed in onCreate)
    return AgencySettings(
      agencyName: 'Belqora Foreign Employment',
      agencyLogoPath: '',
      phone: '+962 7 0000 0000',
      email: 'info@belqora-agency.com',
      address: 'Amman, Jordan',
      defaultSaveFolder: '',
      pdfQuality: 100,
      pngQuality: 100,
      theme: 'light',
      autoSave: true,
      autoOpen: true,
    );
  }

  Future<void> updateSettings(AgencySettings settings) async {
    final db = await DbHelper.database;
    await db.update(
      'agency_settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [settings.id ?? 1],
    );
  }
}
