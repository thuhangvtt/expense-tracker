import '../../../../core/models/spending_jar.dart';
import '../../../../core/models/transaction.dart';

abstract class IJarRepository {
  Future<List<SpendingJar>> getJars(String uid);

  Future<void> createJar(SpendingJar jar);

  Future<void> updateJar(SpendingJar jar);

  Future<void> deleteJar(String jarId);

  Future<List<TransactionModel>> getExpenseTransactions(String uid);
}