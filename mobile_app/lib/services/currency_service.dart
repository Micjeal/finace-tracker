import 'dart:convert';
import 'package:http/http.dart' as http;
import 'settings_service.dart';
import 'cache_service.dart';

class CurrencyService {
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest';
  
  static Future<Map<String, double>> getExchangeRates([String baseCurrency = 'USD']) async {
    try {
      // Try to get cached rates first
      final cachedRates = await CacheService.getExchangeRates();
      if (cachedRates.isNotEmpty) {
        return cachedRates;
      }

      // Fetch from API if no cache
      final response = await http.get(Uri.parse('$_baseUrl/$baseCurrency'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = Map<String, double>.from(data['rates']);
        
        // Cache the rates
        await CacheService.setExchangeRates(rates);
        
        return rates;
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } catch (e) {
      // Return default rates if API fails
      return _getDefaultRates();
    }
  }

  static Map<String, double> _getDefaultRates() {
    return {
      'USD': 1.0,
      'EUR': 0.85,
      'GBP': 0.73,
      'JPY': 110.0,
      'CAD': 1.25,
      'AUD': 1.35,
      'UGX': 3750.0,
      'KES': 130.0,
    };
  }

  static Future<double> convertCurrency(
    double amount,
    String fromCurrency,
    String toCurrency,
  ) async {
    if (fromCurrency == toCurrency) return amount;

    final rates = await getExchangeRates();
    final fromRate = rates[fromCurrency] ?? 1.0;
    final toRate = rates[toCurrency] ?? 1.0;

    // Convert to USD first, then to target currency
    final usdAmount = amount / fromRate;
    return usdAmount * toRate;
  }

  static Future<String> formatCurrency(double amount, [String? currency]) async {
    currency ??= await SettingsService.getCurrency();
    
    final symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'CAD': 'C\$',
      'AUD': 'A\$',
      'UGX': 'UGX ',
      'KES': 'KES ',
    };

    final symbol = symbols[currency] ?? currency;
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  static List<String> getSupportedCurrencies() {
    return ['USD', 'EUR', 'GBP', 'JPY', 'CAD', 'AUD', 'UGX', 'KES'];
  }
}