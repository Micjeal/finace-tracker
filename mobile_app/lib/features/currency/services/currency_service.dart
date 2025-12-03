import 'package:decimal/decimal.dart';

class CurrencyService {
  // TODO: Inject API client and Cache

  Future<Decimal> getExchangeRate(String fromCurrency, String toCurrency) async {
    // Stub implementation
    // In real app: check cache, if missing fetch from API
    if (fromCurrency == toCurrency) return Decimal.one;
    
    // Mock rates
    if (fromCurrency == 'USD' && toCurrency == 'EUR') return Decimal.parse('0.92');
    if (fromCurrency == 'EUR' && toCurrency == 'USD') return Decimal.parse('1.09');
    
    return Decimal.one;
  }

  Future<Decimal> convert(Decimal amount, String fromCurrency, String toCurrency) async {
    final rate = await getExchangeRate(fromCurrency, toCurrency);
    return amount * rate;
  }
}
