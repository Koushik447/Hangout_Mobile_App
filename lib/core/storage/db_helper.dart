import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbTables {
  static const String owners = 'owners';
  static const String schools = 'schools';
  static const String academicYears = 'academic_years';
}

class DbHelper {
  static final DbHelper instance = DbHelper._internal();
  static Database? _db;

  DbHelper._internal();

  Future<Database> get getDb async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "acadion.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      create table if not exists ${DbTables.owners}(
      id TEXT PRIMARY KEY,
      firstName TEXT,
      lastName TEXT,
      email TEXT,
      phoneNumber TEXT,
      role TEXT
      )
      ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.schools} (
        id TEXT PRIMARY KEY,
        schoolName TEXT,
        affiliation TEXT,
        city TEXT,
        state TEXT,
        isVerified INTEGER DEFAULT 0
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Example: Adding a new column in version 2
      // await db.execute('ALTER TABLE ${DbTables.schools} ADD COLUMN motto TEXT');
    }
  }
}
