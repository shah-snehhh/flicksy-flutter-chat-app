import 'package:shared_preferences/shared_preferences.dart';

class PrefManager {
  final String ONBOARD = 'onboard';

  Future<void> setOnboardStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(ONBOARD, value);
  }

  Future<bool> getOnboardStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(ONBOARD) ?? false;
  }
}
