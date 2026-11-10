import 'package:cloud_firestore/cloud_firestore.dart';

class SpendingJar {
  final String id;
  final String userId;
  final String name;
  final double limitAmount;
  final int durationDays;
  final DateTime startDate;
  final String currencyCode;
  final int? iconCodePoint;

  const SpendingJar({
    required this.id,
    required this.userId,
    required this.name,
    required this.limitAmount,
    this.durationDays = 30,
    required this.startDate,
    this.currencyCode = 'VND',
    this.iconCodePoint,
  });

  // Tính ngày kết thúc
  DateTime get endDate => startDate.add(Duration(days: durationDays));

  // Số ngày còn lại
  int get remainingDays {
    final now = DateTime.now();
    final diff = endDate.difference(now).inDays;
    return diff < 0 ? 0 : diff;
  }


  double get dailyLimit => limitAmount / durationDays;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'limitAmount': limitAmount,
      'durationDays': durationDays,
      'startDate': Timestamp.fromDate(startDate),
      'currencyCode': currencyCode,
      'iconCodePoint': iconCodePoint,
    };
  }

  factory SpendingJar.fromMap(Map<String, dynamic> map) {
    return SpendingJar(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      limitAmount: (map['limitAmount'] ?? 0).toDouble(),
      durationDays: map['durationDays'] ?? 30,
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currencyCode: map['currencyCode'] ?? 'VND',
      iconCodePoint: map['iconCodePoint'],
    );
  }

  SpendingJar copyWith({
    String? id,
    String? userId,
    String? name,
    double? limitAmount,
    int? durationDays,
    DateTime? startDate,
    String? currencyCode,
    int? iconCodePoint,
  }) {
    return SpendingJar(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      limitAmount: limitAmount ?? this.limitAmount,
      durationDays: durationDays ?? this.durationDays,
      startDate: startDate ?? this.startDate,
      currencyCode: currencyCode ?? this.currencyCode,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    );
  }
}
