import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;
  static const String _sessionKey = 'user_session';

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  Future<bool> saveSession(String sessionData) async {
    return await _prefs.setString(_sessionKey, sessionData);
  }

  String? getSession() {
    return _prefs.getString(_sessionKey);
  }

  Future<bool> removeSession() async {
    return await _prefs.remove(_sessionKey);
  }

  bool hasSession() {
    return _prefs.containsKey(_sessionKey);
  }

  Future<bool> clearAll() async {
    return await _prefs.clear();
  }
}
