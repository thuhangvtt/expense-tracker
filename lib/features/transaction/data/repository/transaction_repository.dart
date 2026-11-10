import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/transaction.dart';
import '../../../../core/models/category.dart';
abstract class ITransactionRepository {
  Future<({List<TransactionModel> transactions, DocumentSnapshot? lastDoc})> getTransactions({
    required String uid,
    int limit = 20,
    DocumentSnapshot? startAfter,
  });
  Future<void> saveTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String transactionId);
  Future<List<TransactionModel>> getDashboardTransactions({
    required String uid,
    required DateTime startDate,
    required TransactionType type,
  });
}