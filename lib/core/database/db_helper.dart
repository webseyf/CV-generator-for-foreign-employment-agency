import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DbHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    // Initialize FFI for desktop
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final appDocDir = await getApplicationDocumentsDirectory();
    final dbFolder = Directory(p.join(appDocDir.path, 'CV Generator', 'Database'));
    if (!await dbFolder.exists()) {
      await dbFolder.create(recursive: true);
    }
    
    final dbPath = p.join(dbFolder.path, 'cv_generator.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Create Applicants Table
    await db.execute('''
      CREATE TABLE applicants (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        address TEXT,
        nationality TEXT NOT NULL,
        religion TEXT,
        gender TEXT NOT NULL,
        age INTEGER,
        date_of_birth TEXT,
        marital_status TEXT,
        number_of_children INTEGER,
        height REAL,
        weight REAL,
        passport_number TEXT NOT NULL,
        passport_issue_date TEXT,
        passport_expiry_date TEXT,
        passport_place_of_issue TEXT,
        position TEXT,
        monthly_salary TEXT,
        contract_period TEXT,
        english_level TEXT,
        arabic_level TEXT,
        education_level TEXT,
        prev_country TEXT,
        prev_period TEXT,
        prev_remarks TEXT,
        washing INTEGER DEFAULT 0,
        cleaning INTEGER DEFAULT 0,
        cooking INTEGER DEFAULT 0,
        baby_sitting INTEGER DEFAULT 0,
        children_care INTEGER DEFAULT 0,
        ironing INTEGER DEFAULT 0,
        sewing INTEGER DEFAULT 0,
        full_body_photo_path TEXT,
        passport_photo_path TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create Agency Settings Table
    await db.execute('''
      CREATE TABLE agency_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        agency_name TEXT,
        agency_logo_path TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        default_save_folder TEXT,
        pdf_quality INTEGER DEFAULT 100,
        png_quality INTEGER DEFAULT 100,
        theme TEXT DEFAULT 'light',
        auto_save INTEGER DEFAULT 1,
        auto_open INTEGER DEFAULT 1
      )
    ''');

    // Create Recent Files Table
    await db.execute('''
      CREATE TABLE recent_files (
        id TEXT PRIMARY KEY,
        applicant_id TEXT NOT NULL,
        applicant_name TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL,
        generated_at TEXT NOT NULL
      )
    ''');

    // Seed default settings row
    final docDir = await getApplicationDocumentsDirectory();
    final defaultExportDir = p.join(docDir.path, 'CV Generator', 'Applicants');
    await db.insert('agency_settings', {
      'agency_name': 'Belqora Foreign Employment',
      'agency_logo_path': '',
      'phone': '+962 7 0000 0000',
      'email': 'info@belqora-agency.com',
      'address': 'Amman, Jordan',
      'default_save_folder': defaultExportDir,
      'pdf_quality': 100,
      'png_quality': 100,
      'theme': 'light',
      'auto_save': 1,
      'auto_open': 1
    });
  }
}
