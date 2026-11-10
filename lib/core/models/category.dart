import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum TransactionType { expense, income, transfer }

class CategoryModel {
  final String id;
  final String name;
  final int iconCodePoint;
  final String iconFontFamily;
  final String colorHex;
  final TransactionType type;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.iconFontFamily = 'MaterialIcons',
    required this.colorHex,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'colorHex': colorHex,
      'type': type.name,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      iconCodePoint: map['iconCodePoint'] ?? Icons.category.codePoint,
      iconFontFamily: map['iconFontFamily'] ?? 'MaterialIcons',
      colorHex: map['colorHex'] ?? '#000000',
      type: TransactionType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => TransactionType.expense),
    );
  }

  Color get color => Color(int.parse(colorHex.replaceAll('#', '0xFF')));
  // ignore: non_const_argument_for_const_parameter
  IconData get icon => IconData(iconCodePoint, fontFamily: iconFontFamily);

  String get localizedName => CategoryModel.localizeName(name);

  static String localizeName(String rawName) {
    switch (rawName.trim()) {
      case 'Ăn uống':
      case 'food_and_beverage':
      case 'Food & Beverage':
      case 'Food':
        return 'category_food'.tr;
      case 'Di chuyển':
      case 'transportation':
      case 'Transportation':
      case 'Transport':
        return 'category_transport'.tr;
      case 'Thuê nhà':
      case 'housing':
      case 'Housing':
      case 'Rent':
        return 'category_housing'.tr;
      case 'Mua sắm':
      case 'shopping':
      case 'Shopping':
        return 'category_shopping'.tr;
      case 'Lương':
      case 'salary':
      case 'Salary':
        return 'category_salary'.tr;
      case 'Thưởng':
      case 'bonus':
      case 'Bonus':
        return 'category_bonus'.tr;
      case 'Hóa đơn & Tiện ích':
      case 'bills_utilities':
      case 'Bills & Utilities':
        return 'bills_utilities'.tr;
      case 'Giải trí':
      case 'entertainment':
      case 'Entertainment':
        return 'entertainment'.tr;
      case 'Sức khỏe':
      case 'health':
      case 'Health':
        return 'health'.tr;
      case 'Chuyển khoản':
      case 'transfer':
      case 'Transfer':
        return 'transfer'.tr;
      default:
        final translated = rawName.tr;
        return translated.isNotEmpty ? translated : rawName;
    }
  }
}
