import 'package:shared_preferences/shared_preferences.dart';

/// Ключи локальных настроек VOID.
abstract final class PrefsKeys {
  static const apiId = 'void.api_id';
  static const apiHash = 'void.api_hash';
  static const theme = 'void.theme';
  static const glassEnabled = 'void.glass_enabled';
}

/// Минимальная обёртка над SharedPreferences без дополнительных зависимостей.
class Prefs {
  Prefs._();

  static final Future<SharedPreferences> _instance = SharedPreferences.getInstance();

  static Future<SharedPreferences> get instance => _instance;

  static Future<String?> getString(String key) async {
    final p = await instance;
    return p.getString(key);
  }

  static Future<void> setString(String key, String value) async {
    final p = await instance;
    await p.setString(key, value);
  }

  static Future<int?> getInt(String key) async {
    final p = await instance;
    return p.getInt(key);
  }

  static Future<void> setInt(String key, int value) async {
    final p = await instance;
    await p.setInt(key, value);
  }

  static Future<void> remove(String key) async {
    final p = await instance;
    await p.remove(key);
  }
}
