
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TripStorage {
  static const String _key = 'saved_trips';

  // Save trips
  static Future<void> saveTrips(
      List<Map<String, dynamic>> trips) async {
    final prefs = await SharedPreferences.getInstance();

    String data = jsonEncode(trips);

    await prefs.setString(_key, data);
  }

  // Load trips
  static Future<List<Map<String, dynamic>>> loadTrips() async {
    final prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString(_key);

    if (data == null) {
      return [];
    }

    List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((trip) => Map<String, dynamic>.from(trip))
        .toList();
  }

  // Delete all trips
  static Future<void> deleteAllTrips() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}
