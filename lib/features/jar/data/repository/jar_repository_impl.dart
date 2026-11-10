import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/models/spending_jar.dart';
import '../../../../core/models/transaction.dart';
import 'jar_repository.dart';

class JarRepositoryImpl implements IJarRepository {
  final FirebaseFirestore _firestore;

  JarRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<SpendingJar>> getJars(String uid) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.spendingJarsCollection)
        .where('userId', isEqualTo: uid)
        .get();
    return snapshot.docs
        .map((doc) => SpendingJar.fromMap(doc.data()))
        .toList();
  }

  @override
  Future<void> createJar(SpendingJar jar) async {
    await _firestore
        .collection(FirebaseConstants.spendingJarsCollection)
        .doc(jar.id)
        .set(jar.toMap());
  }

  @override
  Future<void> updateJar(SpendingJar jar) async {
    await _firestore
        .collection(FirebaseConstants.spendingJarsCollection)
        .doc(jar.id)
        .update(jar.toMap());
  }

  @override
  Future<void> deleteJar(String jarId) async {
    await _firestore
        .collection(FirebaseConstants.spendingJarsCollection)
        .doc(jarId)
        .delete();
  }

  @override
  Future<List<TransactionModel>> getExpenseTransactions(String uid) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.transactionsCollection)
        .where('userId', isEqualTo: uid)
        .where('type', isEqualTo: 'expense')
        .get();
    return snapshot.docs
        .map((doc) => TransactionModel.fromMap(doc.data()))
        .toList();
  }
}
