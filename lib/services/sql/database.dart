import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:studentapp/model/studentModel.dart';

late Database _db;

Future<void> initDatabase() async {
  String databasesPath = await getDatabasesPath();
  String path = join(databasesPath, 'students.db');

  _db = await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
      CREATE TABLE students(
        id TEXT PRIMARY KEY,
        name TEXT,
        email TEXT,
        rollNo INTEGER,
        department TEXT,
        semester INTEGER,
        cgpa REAL,
        image TEXT
      )
    ''');
    },
  );
}

Future<List<StudentModel>> getAllStudents() async {
  final List<Map<String, dynamic>> maps = await _db.rawQuery('SELECT * FROM students');
  return List.generate(maps.length, (i) {
    return StudentModel.fromJson(maps[i]);
  });
}

Future<void> addStudent(StudentModel student) async {
  await _db.insert(
    'students',
    student.toJson(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<void> editStudent(StudentModel student) async {
  await _db.update(
    'students',
    student.toJson(),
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

// Searches students whose name contains the query (case-insensitive).
// SQL LIKE '%query%' matches any name that contains the typed text anywhere.
Future<List<StudentModel>> searchStudents(String query) async {
  final List<Map<String, dynamic>> maps = await _db.rawQuery(
    'SELECT * FROM students WHERE name LIKE ?',
    ['%$query%'],   // wrapping with % means "contains", not just "starts with"
  );
  return List.generate(maps.length, (i) => StudentModel.fromJson(maps[i]));
}
