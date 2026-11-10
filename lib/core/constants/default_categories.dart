import 'package:expense_tracker/core/models/category.dart';

class DefaultCategories {
  static const List<CategoryModel> expenseCategories = [
    CategoryModel(id: '1', name: 'Ăn uống', iconCodePoint: 0xe556, colorHex: '#FF9800', type: TransactionType.expense), // fastfood
    CategoryModel(id: '2', name: 'Di chuyển', iconCodePoint: 0xe1d5, colorHex: '#2196F3', type: TransactionType.expense), // directions_car
    CategoryModel(id: '3', name: 'Thuê nhà', iconCodePoint: 0xe314, colorHex: '#4CAF50', type: TransactionType.expense), // home
    CategoryModel(id: '4', name: 'Mua sắm', iconCodePoint: 0xe5fc, colorHex: '#E91E63', type: TransactionType.expense), // shopping_bag
  ];

  static const List<CategoryModel> incomeCategories = [
    CategoryModel(id: '5', name: 'Lương', iconCodePoint: 0xe3e8, colorHex: '#4CAF50', type: TransactionType.income), // attach_money
    CategoryModel(id: '6', name: 'Thưởng', iconCodePoint: 0xe8f0, colorHex: '#FFC107', type: TransactionType.income), // card_giftcard
  ];
}
