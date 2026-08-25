import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

class PreferencesStorage {
  PreferencesStorage._(this._preferences);

  final SharedPreferences _preferences;

  static Future<PreferencesStorage> create() async =>
      PreferencesStorage._(await SharedPreferences.getInstance());

  String? get themeMode => _preferences.getString(StorageKeys.themeMode);
  Future<bool> setThemeMode(String value) =>
      _preferences.setString(StorageKeys.themeMode, value);
  bool get notificationPermissionRequested =>
      _preferences.getBool(StorageKeys.notificationPermissionRequested) ??
      false;
  Future<bool> setNotificationPermissionRequested() =>
      _preferences.setBool(StorageKeys.notificationPermissionRequested, true);
}
