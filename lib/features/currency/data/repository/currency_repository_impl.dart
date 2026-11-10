import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/currency.dart';

import 'currency_repository.dart';

class CurrencyRepositoryImpl implements ICurrencyRepository {
  final FirebaseFirestore _firestore;

  CurrencyRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Currency>> getCurrencies() async {
    final snapshot = await _firestore.collection('currencies').get();
    return snapshot.docs.map((doc) => Currency.fromMap(doc.data())).toList();
  }
}
