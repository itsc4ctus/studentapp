import 'package:shared_preferences/shared_preferences.dart';
import 'package:studentapp/model/usermodel.dart';

/// UserPreferences is a helper class that wraps SharedPreferences.
/// It is responsible for:
///   1. Saving a logged-in user's data to device storage.
///   2. Reading that data back to keep the user logged in after app restarts.
///   3. Clearing the data when the user logs out.
///
/// SharedPreferences stores data as simple key-value pairs on the device disk.
/// Think of it like a small, persistent Map<String, dynamic> that survives
/// even after the app is closed.
///
/// Supported value types: String, int, double, bool, List<String>
/// It does NOT support complex objects directly — you must convert them to
/// primitive types first (we use individual String keys here).
class UserPreferences {
  // ─────────────────────────────────────────────────────────────
  // STEP 1 — Define keys
  //
  // Keys are just constant Strings. They act as the "variable name"
  // inside SharedPreferences. Using constants avoids typos.
  // ─────────────────────────────────────────────────────────────
  static const String _keyUsername = 'username';
  static const String _keyPassword = 'password';
  static const String _keyIsLoggedIn = 'is_logged_in';

  // ─────────────────────────────────────────────────────────────
  // STEP 2 — Get the SharedPreferences instance
  //
  // SharedPreferences.getInstance() is async because it reads from
  // the device's disk. You must await it before reading or writing.
  // ─────────────────────────────────────────────────────────────

  /// Saves the user to SharedPreferences and marks them as logged in.
  ///
  /// How it works step-by-step:
  ///   1. Await SharedPreferences.getInstance() to open the storage.
  ///   2. Call prefs.setString(key, value) to write each field.
  ///   3. Call prefs.setBool(key, value) to write the login flag.
  ///
  /// All write methods return Future<bool> (true = success).
  static Future<void> saveUser(UserModel user) async {
    // Opens the SharedPreferences storage file on the device.
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Write each field separately using its key.
    // setString(key, value) → stores a String under that key.
    await prefs.setString(_keyUsername, user.username);
    await prefs.setString(_keyPassword, user.password);

    // setBool(key, value) → stores a bool under that key.
    // We set this to true to remember that the user has logged in.
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  /// Reads the saved user from SharedPreferences.
  ///
  /// How it works:
  ///   1. Await SharedPreferences.getInstance() to open the storage.
  ///   2. Use prefs.getString(key) to read each String field.
  ///      Returns null if the key doesn't exist yet.
  ///   3. Build a UserModel from the retrieved values.
  ///   4. Return null if no user has been saved.
  static Future<UserModel?> getUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // getString(key) → reads the String stored under that key.
    // Returns null if nothing was saved for that key.
    final String? username = prefs.getString(_keyUsername);
    final String? password = prefs.getString(_keyPassword);

    // If either value is missing, no user was ever saved → return null.
    if (username == null || password == null) return null;

    // Reconstruct and return the UserModel from stored values.
    return UserModel(username: username, password: password);
  }

  /// Checks whether a user is currently marked as logged in.
  ///
  /// How it works:
  ///   1. Opens SharedPreferences.
  ///   2. Reads the bool stored under _keyIsLoggedIn.
  ///   3. Returns false if the key doesn't exist (first launch).
  ///
  /// Use this in the SplashScreen to decide where to navigate:
  ///   - true  → go to HomeScreen (user is already logged in)
  ///   - false → go to LoginScreen (user must log in)
  static Future<bool> isLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // getBool(key) → reads the bool stored under that key.
    // The ?? false means: if nothing is stored yet, default to false.
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

 

  /// Clears all saved user data (called on logout).
  ///
  /// How it works:
  ///   1. Opens SharedPreferences.
  ///   2. Removes each key we wrote, or calls prefs.clear() to wipe all keys.
  ///
  /// After this, isLoggedIn() returns false and getUser() returns null.
  static Future<void> clearUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // remove(key) deletes a single key-value pair.
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyPassword);
    await prefs.remove(_keyIsLoggedIn);

    // Alternative: prefs.clear() removes ALL keys (use with caution
    // if your app stores other unrelated preferences).
  }
}
