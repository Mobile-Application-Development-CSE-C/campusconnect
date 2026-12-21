import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/campus_record.dart';
import '../models/student.dart';
import 'database_init_stub.dart'
    if (dart.library.io) 'database_init_io.dart'
    if (dart.library.js_interop) 'database_init_web.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String databaseName = 'campus_connect.db';
  static const int _databaseVersion = 1;

  static const String studentsTable = 'students';
  static const String campusRecordsTable = 'campus_records';

  Database? _database;
  bool _initialized = false;

  /// Ensures the platform-appropriate sqflite factory is registered once.
  static void ensureInitialized() {
    initPlatformDatabaseFactory();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    if (!_initialized) {
      ensureInitialized();
      _initialized = true;
    }

    final dbPath = kIsWeb
        ? databaseName
        : p.join(await getDatabasesPath(), databaseName);

    return openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $studentsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        register_no TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        department TEXT NOT NULL,
        year TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $campusRecordsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        student_reg_no TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();

    final seedStudents = [
      Student(
        registerNo: '24CS401',
        name: 'Vijaya Lakshmi',
        department: 'CSE',
        year: 'II Year',
        email: 'vijayalakshmi@campusconnect.edu',
        phone: '9876543210',
        createdAt: now,
      ),
      Student(
        registerNo: '24CS409',
        name: 'Venkatesh V',
        department: 'CSE',
        year: 'II Year',
        email: 'venkatesh@campusconnect.edu',
        phone: '9876501234',
        createdAt: now,
      ),
      Student(
        registerNo: '24EC214',
        name: 'Ananya Sharma',
        department: 'ECE',
        year: 'III Year',
        email: 'ananya.s@campusconnect.edu',
        phone: '9845011223',
        createdAt: now,
      ),
    ];

    for (final student in seedStudents) {
      await db.insert(
        studentsTable,
        student.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    final seedRecords = [
      CampusRecord(
        category: 'Event Registration',
        title: 'Flutter & Mobile App Hackathon',
        description: 'Registered for the 24-hour Campus Tech Hackathon at Main Auditorium.',
        studentRegNo: '24CS401',
        status: 'Registered',
        createdAt: now,
      ),
      CampusRecord(
        category: 'Lost Item',
        title: 'Blue Scientific Calculator',
        description: 'Casio fx-991EX left in Seminar Hall B after morning session.',
        studentRegNo: '24CS409',
        status: 'Open',
        createdAt: now,
      ),
      CampusRecord(
        category: 'Found Item',
        title: 'College ID Card Holder',
        description: 'Found near Central Library entrance and submitted to security desk.',
        studentRegNo: '24EC214',
        status: 'Resolved',
        createdAt: now,
      ),
    ];

    for (final record in seedRecords) {
      await db.insert(campusRecordsTable, record.toMap());
    }
  }

  /// Opens an isolated in-memory database for unit/widget tests.
  @visibleForTesting
  void useTestDatabase(Database db) {
    _database = db;
    _initialized = true;
  }

  @visibleForTesting
  Future<void> createTablesForTest(Database db) => _onCreate(db, _databaseVersion);

  // -------------------- STUDENT CRUD --------------------

  Future<int> insertStudent(Student student) async {
    final db = await database;
    return db.insert(
      studentsTable,
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Student>> getStudents({
    String query = '',
    String department = 'All',
  }) async {
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      final pattern = '%$trimmed%';
      whereClauses.add(
        '(name LIKE ? OR register_no LIKE ? OR department LIKE ? OR email LIKE ?)',
      );
      whereArgs.addAll([pattern, pattern, pattern, pattern]);
    }

    if (department != 'All') {
      whereClauses.add('department = ?');
      whereArgs.add(department);
    }

    final maps = await db.query(
      studentsTable,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );

    return maps.map(Student.fromMap).toList();
  }

  Future<int> updateStudent(Student student) async {
    if (student.id == null) {
      throw ArgumentError('Cannot update student without an id');
    }
    final db = await database;
    return db.update(
      studentsTable,
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete(
      studentsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- CAMPUS RECORDS CRUD --------------------

  Future<int> insertCampusRecord(CampusRecord record) async {
    final db = await database;
    return db.insert(campusRecordsTable, record.toMap());
  }

  Future<List<CampusRecord>> getCampusRecords({
    String query = '',
    String category = 'All',
  }) async {
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      final pattern = '%$trimmed%';
      whereClauses.add(
        '(title LIKE ? OR description LIKE ? OR student_reg_no LIKE ?)',
      );
      whereArgs.addAll([pattern, pattern, pattern]);
    }

    if (category != 'All') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    final maps = await db.query(
      campusRecordsTable,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );

    return maps.map(CampusRecord.fromMap).toList();
  }

  Future<int> updateCampusRecord(CampusRecord record) async {
    if (record.id == null) {
      throw ArgumentError('Cannot update campus record without an id');
    }
    final db = await database;
    return db.update(
      campusRecordsTable,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteCampusRecord(int id) async {
    final db = await database;
    return db.delete(
      campusRecordsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getSummaryCounts() async {
    final db = await database;
    final studentCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $studentsTable'),
        ) ??
        0;
    final recordCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $campusRecordsTable'),
        ) ??
        0;
    return {
      'students': studentCount,
      'records': recordCount,
    };
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
