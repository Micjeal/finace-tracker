import 'package:shared_preferences/shared_preferences.dart';
import 'biometric_service.dart';
import 'settings_service.dart';

class AuthService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userIdKey = 'user_id';
  static const String _sessionTokenKey = 'session_token';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  static Future<void> login(String userId, String sessionToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_sessionTokenKey, sessionToken);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_sessionTokenKey);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<String?> getSessionToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionTokenKey);
  }

  static Future<bool> authenticateWithBiometrics() async {
    final biometricEnabled = await SettingsService.getBiometric();
    if (!biometricEnabled) return true;

    final isAvailable = await BiometricService.isAvailable();
    if (!isAvailable) return true;

    return await BiometricService.authenticate();
  }

  static Future<bool> authenticateWithPin(String enteredPin) async {
    final storedPin = await SettingsService.getPin();
    if (storedPin == null) return true;

    return enteredPin == storedPin;
  }

  static Future<bool> requiresAuthentication() async {
    final biometricEnabled = await SettingsService.getBiometric();
    final hasPin = await SettingsService.getPin() != null;
    
    return biometricEnabled || hasPin;
  }
}