import 'package:shared_preferences/shared_preferences.dart';

class MapPreferences {
  static const String _keyLatitude = 'latitude';
  static const String _keyLongitude = 'longitude';

  Future<void> saveMapLocation(double latitude, double longitude) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyLatitude, latitude);
    await prefs.setDouble(_keyLongitude, longitude);
  }

  Future<Map<String, double>?> getMapLocation() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final double? latitude = prefs.getDouble(_keyLatitude);
    final double? longitude = prefs.getDouble(_keyLongitude);
    if (latitude != null && longitude != null) {
      return {'latitude': latitude, 'longitude': longitude};
    }
    return null;
  }

  // Removes saved lat/lng from SharedPreferences.
  // After this, getMapLocation() will return null.
  Future<void> clearMapLocation() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLatitude);
    await prefs.remove(_keyLongitude);
  }
}