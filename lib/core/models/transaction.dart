import 'package:cloud_firestore/cloud_firestore.dart';
import 'category.dart';

class TransactionModel {
  final String id;
  final String userId;
  final double amount;          // Số tiền gốc (theo currencyCode)
  final String currencyCode;   // Loại tiền user nhập
  final double baseAmount;     // Số tiền đã quy đổi sang baseCurrency
  final String baseCurrency;   // Tiền tệ gốc của user
  final TransactionType type;
  final CategoryModel category;
  final String note;
  final DateTime date;
  final String? jarId;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currencyCode,
    required this.baseAmount,
    required this.baseCurrency,
    required this.type,
    required this.category,
    this.note = '',
    required this.date,
    this.jarId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'currencyCode': currencyCode,
      'baseAmount': baseAmount,
      'baseCurrency': baseCurrency,
      'type': type.name,
      'category': category.toMap(),
      'note': note,
      'date': Timestamp.fromDate(date),
      'jarId': jarId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      currencyCode: map['currencyCode'] ?? 'USD',
      baseAmount: (map['baseAmount'] ?? map['amount'] ?? 0).toDouble(),
      baseCurrency: map['baseCurrency'] ?? map['currencyCode'] ?? 'VND',
      type: TransactionType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => TransactionType.expense),
      category: CategoryModel.fromMap(map['category'] ?? {}),
      note: map['note'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      jarId: map['jarId'],
    );
  }
}
