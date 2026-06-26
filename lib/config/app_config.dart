import 'package:shared_preferences/shared_preferences.dart';

const _kBaseUrlKey = 'server_base_url';
const _kDefaultUrl = 'http://raspberrypi.local:8080';

class AppConfig {
  static String _baseUrl = _kDefaultUrl;

  static String get baseUrl => _baseUrl;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_kBaseUrlKey) ?? _kDefaultUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    _baseUrl = url.trim().replaceAll(RegExp(r'/$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrlKey, _baseUrl);
  }

  static Future<bool> hasStoredUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_kBaseUrlKey);
  }
}
