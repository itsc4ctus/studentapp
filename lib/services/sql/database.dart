import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:studentapp/model/studentModel.dart';

late Database _db;

Future<void> initDatabase() async {
  String databasesPath = await getDatabasesPath();
  String path = join(databasesPath, 'students.db');

  _db = await openDatabase(
    path,
    // Bumped to version 2 to add the 'username' column.
    // SQLite databases are versioned — when the version number increases,
    // onUpgrade is called so we can ALTER the existing table instead of
    // losing all data by recreating it.
    version: 2,
    onCreate: (db, version) async {
      // Called ONLY on a brand-new install (no existing file).
      // Creates the table with the 'username' column from the start.
      await db.execute('''
      CREATE TABLE students(
        id         TEXT PRIMARY KEY,
        name       TEXT,
        email      TEXT,
        rollNo     INTEGER,
        department TEXT,
        semester   INTEGER,
        cgpa       REAL,
        image      TEXT,
        username   TEXT
      )
    ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      // Called when the user already has the old DB (version 1) installed.
      // We can't recreate the table (data would be lost), so we ALTER it
      // to add the missing column.
      if (oldVersion < 2) {
        // ALTER TABLE adds a column to an existing table without touching data.
        // Existing rows will get NULL for this column — that's fine.
        await db.execute(
          "ALTER TABLE students ADD COLUMN username TEXT",
        );
      }
    },
  );
}

// ── READ: only students belonging to [username] ───────────────────────────────

/// Returns all students added by [username].
///
/// SQL: SELECT * FROM students WHERE username = ?
Future<List<StudentModel>> getAllStudents(String username) async {
  final List<Map<String, dynamic>> maps = await _db.query(
    'students',
    where: 'username = ?',
    whereArgs: [username],
  );
  return List.generate(maps.length, (i) => StudentModel.fromJson(maps[i]));
}

// ── WRITE: username is already stamped on the StudentModel ───────────────────

Future<void> addStudent(StudentModel student) async {
  await _db.insert(
    'students',
    student.toJson(), // includes username field
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<void> editStudent(StudentModel student) async {
  await _db.update(
    'students',
    student.toJson(), // includes username field
    where: 'id = ?',
    whereArgs: [student.id],
  );
}

Future<void> deleteStudent(String id) async {
  await _db.delete(
    'students',
    where: 'id = ?',
    whereArgs: [id],
  );
}

// ── SEARCH: scoped to [username] ─────────────────────────────────────────────

/// Searches students whose name contains [query], scoped to [username].
///
/// SQL: SELECT * FROM students WHERE username = ? AND name LIKE ?
Future<List<StudentModel>> searchStudents(String query, String username) async {
  final List<Map<String, dynamic>> maps = await _db.rawQuery(
    'SELECT * FROM students WHERE username = ? AND name LIKE ?',
    [username, '%$query%'],
  );
  return List.generate(maps.length, (i) => StudentModel.fromJson(maps[i]));
}
