import 'package:shared_preferences/shared_preferences.dart';
import 'hive_service.dart';

class SettingsService {
  static const String _currencyKey = 'default_currency';
  static const String _localeKey = 'locale';
  static const String _notificationsKey = 'notifications';
  static const String _darkModeKey = 'dark_mode';
  static const String _offlineSyncKey = 'offline_sync';
  static const String _biometricKey = 'biometric_auth';
  static const String _pinKey = 'pin_lock';

  static Future<String> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? 'USD';
  }

  static Future<void> setCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);
  }

  static Future<String> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey) ?? 'en_US';
  }

  static Future<void> setLocale(String locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale);
  }

  static Future<bool> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  static Future<void> setNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> setDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, enabled);
  }

  static Future<bool> getOfflineSync() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_offlineSyncKey) ?? true;
  }

  static Future<void> setOfflineSync(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_offlineSyncKey, enabled);
  }



  static Future<String?> getPin() async {
    return HiveService.getPin();
  }

  static Future<void> setPin(String? pin) async {
    if (pin != null) {
      await HiveService.setPin(pin);
    }
  }

  static Future<bool> getBiometric() async {
    try {
      return HiveService.getBiometric();
    } catch (e) {
      return false;
    }
  }

  static Future<void> setBiometric(bool enabled) async {
    try {
      await HiveService.setBiometric(enabled);
    } catch (e) {
      // Handle error silently
    }
  }
}