import '../../../../core/models/currency.dart';

abstract class ICurrencyRepository {
  Future<List<Currency>> getCurrencies();
}