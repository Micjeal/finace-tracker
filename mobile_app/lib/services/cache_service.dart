import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Clear specific cache keys while preserving user settings
    final keysToRemove = <String>[];
    final allKeys = prefs.getKeys();
    
    for (String key in allKeys) {
      if (key.startsWith('cache_') || 
          key.startsWith('temp_') ||
          key.startsWith('exchange_rates_')) {
        keysToRemove.add(key);
      }
    }
    
    for (String key in keysToRemove) {
      await prefs.remove(key);
    }
  }

  static Future<void> setCacheData(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cache_$key', value);
  }

  static Future<String?> getCacheData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('cache_$key');
  }

  static Future<void> setExchangeRates(Map<String, double> rates) async {
    final prefs = await SharedPreferences.getInstance();
    for (var entry in rates.entries) {
      await prefs.setDouble('exchange_rates_${entry.key}', entry.value);
    }
    await prefs.setInt('exchange_rates_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  static Future<Map<String, double>> getExchangeRates() async {
    final prefs = await SharedPreferences.getInstance();
    final rates = <String, double>{};
    final keys = prefs.getKeys().where((key) => key.startsWith('exchange_rates_'));
    
    for (String key in keys) {
      if (key != 'exchange_rates_timestamp') {
        final currency = key.replaceFirst('exchange_rates_', '');
        rates[currency] = prefs.getDouble(key) ?? 1.0;
      }
    }
    
    return rates;
  }
}