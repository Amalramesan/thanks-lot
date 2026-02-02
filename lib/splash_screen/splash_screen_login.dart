import 'package:shared_preferences/shared_preferences.dart';

class SplashLogic {
  static const _lastOpenKey = 'last_open_time';
  static const _fiveHours = 5 * 60 * 60 * 1000;

  static Future<bool> shouldShowSplash() async {
    final prefs = await SharedPreferences.getInstance();
    final lastOpen = prefs.getInt(_lastOpenKey);
    final now = DateTime.now().millisecondsSinceEpoch;

    if (lastOpen == null) {
      await prefs.setInt(_lastOpenKey, now);
      return true; // First launch
    }

    if (now - lastOpen >= _fiveHours) {
      await prefs.setInt(_lastOpenKey, now);
      return true; 
    }

    return false;
  }
}
