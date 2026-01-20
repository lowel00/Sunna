import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _prayerTimesKey = 'prayerTimes';
  static const String _lastFetchTimestampKey = 'lastFetchTimestamp';

  // ezan vakitlerini telefona kaydeder
  Future<void> savePrayerTimes(String prayerTimesJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prayerTimesKey, prayerTimesJson);
  }

  //ezan vakitlerini telefondan okur
  Future<String?> loadPrayerTimes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prayerTimesKey);
  }

  // en son apiden ne zaman namaz vakti çekilmiş onu kaydeder
  Future<void> saveLastFetchTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_lastFetchTimestampKey, timestamp);
  }

  // kayıtlı son timestampi geri döndürür
  Future<int?> loadLastFetchTimestamp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lastFetchTimestampKey);
  }
}
