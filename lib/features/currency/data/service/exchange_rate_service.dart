import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ExchangeRateService {
  static final ExchangeRateService _instance = ExchangeRateService._internal();
  factory ExchangeRateService() => _instance;
  ExchangeRateService._internal();

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  final Map<String, Map<String, double>> _cache = {};
  final Map<String, DateTime> _cacheTime = {};
  static const _cacheDuration = Duration(hours: 1);

  Future<double> getRate(String fromCurrency, String toCurrency) async {
    if (fromCurrency == toCurrency) return 1.0;

    final cached = _getFromCache(fromCurrency, toCurrency);
    if (cached != null) return cached;

    try {
      final response = await _dio.get(
        'https://open.er-api.com/v6/latest/$fromCurrency',
      );

      if (response.statusCode == 200 && response.data != null) {
        final rates = Map<String, double>.from(
          (response.data['rates'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          ),
        );
        // Lưu cache cho toàn bộ rates của fromCurrency
        _cache[fromCurrency] = rates;
        _cacheTime[fromCurrency] = DateTime.now();

        return rates[toCurrency] ?? 1.0;
      }
    } on DioException catch (e, stackTrace) {
      Get.log('DioException getRate [${e.type}]: ${e.message}\n$stackTrace', isError: true);
      return 1.0;
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException getRate: $e\n$stackTrace', isError: true);
      return 1.0;
    } catch (e, stackTrace) {
      Get.log('Lỗi getRate API: $e\n$stackTrace', isError: true);
      return 1.0;
    }
    return 1.0;
  }

  // Quy đổi số tiền từ fromCurrency sang toCurrency
  Future<double> convert(
      double amount, String fromCurrency, String toCurrency) async {
    try {
      final rate = await getRate(fromCurrency, toCurrency);
      return amount * rate;
    } catch (e, stackTrace) {
      Get.log('Lỗi convert: $e\n$stackTrace', isError: true);
      return amount;
    }
  }

  double? _getFromCache(String from, String to) {
    try {
      final cacheEntry = _cache[from];
      final cacheEntryTime = _cacheTime[from];
      if (cacheEntry == null || cacheEntryTime == null) return null;
      if (DateTime.now().difference(cacheEntryTime) > _cacheDuration) {
        _cache.remove(from);
        _cacheTime.remove(from);
        return null;
      }
      return cacheEntry[to];
    } catch (e, stackTrace) {
      Get.log('Lỗi _getFromCache: $e\n$stackTrace', isError: true);
      return null;
    }
  }
}
