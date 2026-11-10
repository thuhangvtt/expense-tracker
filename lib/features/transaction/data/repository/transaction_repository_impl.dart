import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/models/transaction.dart';
import 'transaction_repository.dart';
import '../../../../core/models/category.dart';
class TransactionRepositoryImpl implements ITransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  @override
  Future<({List<TransactionModel> transactions, DocumentSnapshot? lastDoc})>
      getTransactions({
    required String uid,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    var query = _firestore
        .collection(FirebaseConstants.transactionsCollection)
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    final transactions = snapshot.docs
        .map((doc) => TransactionModel.fromMap(doc.data()))
        .toList();
    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

    return (transactions: transactions, lastDoc: lastDoc);
  }

  @override
  Future<void> saveTransaction(TransactionModel transaction) async {
    await _firestore
        .collection(FirebaseConstants.transactionsCollection)
        .doc(transaction.id)
        .set(transaction.toMap());
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    await _firestore
        .collection(FirebaseConstants.transactionsCollection)
        .doc(transactionId)
        .delete();
  }

  @override
  Future<List<TransactionModel>> getDashboardTransactions({
    required String uid,
    required DateTime startDate,
    required TransactionType type,
  }) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.transactionsCollection)
        .where('userId', isEqualTo: uid)
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => TransactionModel.fromMap(doc.data()))
        .where((tx) => tx.type == type)
        .toList();
  }
}
