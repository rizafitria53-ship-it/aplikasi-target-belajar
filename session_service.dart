import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _nameKey = 'user_name';
  static const _rememberKey = 'remember_user';

  Future<void> login(String name, {required bool remember}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
    await prefs.setBool(_rememberKey, remember);
  }

  Future<String> currentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey) ?? '';
  }

  Future<bool> isRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberKey) ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.setBool(_rememberKey, false);
  }
}
