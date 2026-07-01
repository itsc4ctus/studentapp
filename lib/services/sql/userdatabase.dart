// ─────────────────────────────────────────────────────────────────────────────
// IMPORTS
// ─────────────────────────────────────────────────────────────────────────────

// 'sqflite' is the Flutter package that lets us use SQLite on mobile.
// SQLite is a lightweight database stored as a single file on the device.
// Think of it as a tiny Excel-like database built right into your app.
import 'package:sqflite/sqflite.dart';

// 'path' helps us build the correct file-system path to the database file,
// e.g.  /data/user/0/com.example.app/databases/user_database.db
import 'package:path/path.dart';

// Our own UserModel — the blueprint that describes what a "user" looks like.
import 'package:studentapp/model/usermodel.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CLASS: UserDatabase
// ─────────────────────────────────────────────────────────────────────────────

/// A helper class that manages all SQLite operations for users.
///
/// We use the **Singleton** pattern here, which means only ONE instance of
/// this class will ever exist in the whole app.
/// This prevents multiple connections being opened to the same database file,
/// which could corrupt data.
class UserDatabase {
  // ── Singleton setup ──────────────────────────────────────────────────────

  // A private named constructor.
  // The underscore (_) makes it accessible only inside this class,
  // so nobody outside can call  UserDatabase()  directly.
  UserDatabase._internal();

  // The single, shared instance stored in a static variable.
  // 'static' means it belongs to the CLASS, not to any one object.
  static final UserDatabase instance = UserDatabase._internal();

  // ── Database object ───────────────────────────────────────────────────────

  // The actual sqflite Database object.
  // '?' means it can be null — it starts as null and gets assigned later
  // when we call _initDatabase() for the first time.
  Database? _database;

  // ── Lazy initialisation ───────────────────────────────────────────────────

  /// Returns the database, creating it if it doesn't exist yet.
  ///
  /// This is called a "lazy getter":
  ///   - First call  → opens/creates the file and returns it.
  ///   - Every call after that → returns the already-open database instantly.
  Future<Database> get database async {
    // If _database is not null, someone already opened it → just return it.
    if (_database != null) return _database!;

    // Otherwise open/create it for the first time.
    _database = await _initDatabase();
    return _database!;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 1 — Opening / Creating the database file
  // ─────────────────────────────────────────────────────────────────────────

  /// Opens an existing database or creates a brand-new one.
  ///
  /// [getDatabasesPath()] returns the device folder where SQLite files live.
  /// [join()]             combines that folder with our chosen filename.
  /// [openDatabase()]     opens the file; if it doesn't exist it creates it
  ///                      and calls [onCreate] so we can set up our tables.
  Future<Database> _initDatabase() async {
    // Get the path to the databases directory on the device.
    // e.g. /data/user/0/com.example.studentapp/databases
    final databasesPath = await getDatabasesPath();

    // Build the full path: .../databases/user_database.db
    final path = join(databasesPath, 'user_database.db');

    // Open (or create) the database at that path.
    return await openDatabase(
      path,

      // 'version' is used for migrations.
      // If you later change the table structure, you bump this number and
      // handle the migration inside [onUpgrade].
      version: 1,

      // [onCreate] is called ONLY the very first time (when the file doesn't
      // exist yet). Here we run our SQL to create tables.
      onCreate: _onCreate,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 2 — Creating the table
  // ─────────────────────────────────────────────────────────────────────────

  // Table name stored as a constant so we never have a typo.
  static const String _tableName = 'users';

  // Column names — same constants pattern to avoid typos.
  static const String _colUsername = 'username';
  static const String _colPassword = 'password';
  static const String _colIsLoggedIn = 'is_logged_in';

  /// Called automatically by sqflite when the database is first created.
  ///
  /// SQL breakdown:
  ///
  ///   CREATE TABLE IF NOT EXISTS users (
  ///       username     TEXT PRIMARY KEY,   <- unique id, no duplicates allowed
  ///       password     TEXT NOT NULL,      <- cannot be empty/null
  ///       is_logged_in INTEGER NOT NULL    <- SQLite has no BOOLEAN type,
  ///                            DEFAULT 0     we use 0 = false, 1 = true
  ///   )
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableName (
        $_colUsername     TEXT    PRIMARY KEY,
        $_colPassword     TEXT    NOT NULL,
        $_colIsLoggedIn   INTEGER NOT NULL DEFAULT 0
      )
    ''');
    // After this runs, our "users" table exists and is ready to store rows.
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 3 — ADD a user  (INSERT)
  // ─────────────────────────────────────────────────────────────────────────

  /// Inserts a new [UserModel] into the database.
  ///
  /// Returns the rowId of the newly inserted row (a positive integer).
  /// Returns 0 if the username already exists (because of PRIMARY KEY).
  ///
  /// SQL equivalent:
  ///   INSERT OR IGNORE INTO users (username, password, is_logged_in)
  ///   VALUES ('alice', 'secret', 0);
  Future<int> addUser(UserModel user) async {
    // Always access the database through the getter so it's guaranteed open.
    final db = await database;

    // db.insert() builds the INSERT statement for us from a Map.
    // UserModel.toMap() gives us: { 'username': ..., 'password': ... }
    // We merge in is_logged_in = 0 (not logged in by default).
    return await db.insert(
      _tableName,        // table name
      {
        ...user.toMap(), // spread the model's fields into the map
        _colIsLoggedIn: 0, // default: not logged in
      },
      // ConflictAlgorithm.ignore → if the username already exists,
      // skip silently instead of throwing an error.
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    // Returns the rowId (>= 1) on success, or 0 if the row was ignored.
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 3b — CHECK if a username is already taken  (SELECT COUNT)
  // ─────────────────────────────────────────────────────────────────────────

  /// Returns [true] if a row with [username] already exists in the table.
  ///
  /// Use this BEFORE calling [addUser] to give the user a clear error
  /// instead of silently ignoring the duplicate.
  ///
  /// SQL equivalent:
  ///   SELECT COUNT(*) FROM users WHERE username = 'alice';
  Future<bool> userExists(String username) async {
    final db = await database;

    // db.rawQuery lets us run any SQL we want.
    // COUNT(*) returns the number of matching rows — 0 or 1 here
    // because username is a PRIMARY KEY (unique).
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_tableName WHERE $_colUsername = ?',
      [username],
    );

    // result is always a list with one row: [{'count': 0}] or [{'count': 1}]
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0; // true = username is taken
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 4 — DELETE a user  (DELETE)
  // ─────────────────────────────────────────────────────────────────────────

  /// Deletes the user with the given [username] from the database.
  ///
  /// Returns the number of rows deleted (1 = success, 0 = not found).
  ///
  /// SQL equivalent:
  ///   DELETE FROM users WHERE username = 'alice';
  Future<int> deleteUser(String username) async {
    final db = await database;

    return await db.delete(
      _tableName,                  // table name
      where: '$_colUsername = ?',  // the WHERE clause  ('?' is a placeholder)
      whereArgs: [username],       // sqflite replaces '?' with this value
      // Using '?' placeholders instead of string interpolation
      // protects us from SQL Injection attacks.
    );
    // Returns 1 if a row was deleted, 0 if no matching row was found.
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 5 — CHECK if the user is logged in  (SELECT)
  // ─────────────────────────────────────────────────────────────────────────

  /// Returns [true] if [username] exists AND their `is_logged_in` flag is 1.
  ///
  /// SQL equivalent:
  ///   SELECT is_logged_in FROM users WHERE username = 'alice' LIMIT 1;
  Future<bool> isUserLoggedIn(String username) async {
    final db = await database;

    // db.query() is a safe SELECT helper.
    // It returns a List<Map<String, dynamic>> — each Map represents one row.
    final List<Map<String, dynamic>> result = await db.query(
      _tableName,                 // table to read from
      columns: [_colIsLoggedIn],  // only fetch the column we actually need
      where: '$_colUsername = ?', // filter by username
      whereArgs: [username],
      limit: 1,                   // we only need the first match
    );

    // If the list is empty, no such user exists → not logged in.
    if (result.isEmpty) return false;

    // result.first is the first (and only) row Map.
    // We compare to 1 to convert the SQLite integer back to a Dart bool.
    return result.first[_colIsLoggedIn] == 1;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STEP 6 — SET the login state  (UPDATE)
  // ─────────────────────────────────────────────────────────────────────────
  // You said "no update needed" for user data (name/password), but we still
  // need to flip the is_logged_in column when the user logs in / logs out.
  // This is a targeted UPDATE on a single column — not a full edit screen.

  /// Marks [username] as logged in (sets `is_logged_in = 1`).
  ///
  /// SQL equivalent:
  ///   UPDATE users SET is_logged_in = 1 WHERE username = 'alice';
  Future<void> setLoggedIn(String username) async {
    final db = await database;

    await db.update(
      _tableName,
      {_colIsLoggedIn: 1},         // the column + new value to write
      where: '$_colUsername = ?',
      whereArgs: [username],
    );
  }

  /// Marks [username] as logged out (sets `is_logged_in = 0`).
  ///
  /// SQL equivalent:
  ///   UPDATE users SET is_logged_in = 0 WHERE username = 'alice';
  Future<void> setLoggedOut(String username) async {
    final db = await database;

    await db.update(
      _tableName,
      {_colIsLoggedIn: 0},
      where: '$_colUsername = ?',
      whereArgs: [username],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BONUS — Fetch a single user  (useful for login validation)
  // ─────────────────────────────────────────────────────────────────────────

  /// Returns the first [UserModel] whose `is_logged_in` flag is 1,
  /// or null if nobody is currently logged in.
  ///
  /// Called by the splash screen to decide whether to skip the login gate.
  ///
  /// SQL equivalent:
  ///   SELECT * FROM users WHERE is_logged_in = 1 LIMIT 1;
  Future<UserModel?> getLoggedInUser() async {
    final db = await database;

    final List<Map<String, dynamic>> rows = await db.query(
      _tableName,
      where: '$_colIsLoggedIn = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  /// Returns the [UserModel] for [username], or null if not found.
  ///
  /// Use this to validate a login:
  ///   1. Fetch the user by username.
  ///   2. Compare the stored password with what the user typed in the form.
  ///
  /// SQL equivalent:
  ///   SELECT * FROM users WHERE username = 'alice' LIMIT 1;
  Future<UserModel?> getUser(String username) async {
    final db = await database;

    final List<Map<String, dynamic>> rows = await db.query(
      _tableName,
      where: '$_colUsername = ?',
      whereArgs: [username],
      limit: 1,
    );

    // If no row came back, return null (user doesn't exist).
    if (rows.isEmpty) return null;

    // UserModel.fromMap() converts the raw Map row into a UserModel object.
    return UserModel.fromMap(rows.first);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CLEANUP — Close the database connection
  // ─────────────────────────────────────────────────────────────────────────

  /// Closes the database connection and releases the file handle.
  ///
  /// Call this when the app is shutting down (e.g. in a dispose() method).
  /// Not strictly required on mobile, but is good practice.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null; // Reset so it can be reopened if needed later.
    }
  }
}

