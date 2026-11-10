import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:expense_tracker/widgets/app_theme.dart';
import 'package:get/get.dart';
import 'package:expense_tracker/core/models/category.dart';
import 'package:expense_tracker/features/transaction/domain/transaction_controller.dart';
import '../../../core/constants/default_categories.dart';
import '../../../widgets/app_color.dart';

class CategorySelectionBottomSheet extends StatelessWidget {
  final TransactionController controller;
  const CategorySelectionBottomSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'select_category'.tr,
            style: AppTypography.titleBold,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              final type = controller.selectedType.value;
              final categories = type == TransactionType.expense
                  ? DefaultCategories.expenseCategories
                  : DefaultCategories.incomeCategories;

              if (categories.isEmpty) {
                return Center(
                  child: Text(
                    'no_categories'.tr,
                    style: AppTypography.bodySmallSub,
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: categories.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected =
                      controller.selectedCategory.value?.id == cat.id;

                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Icon(cat.icon, color: cat.color, size: 24),
                    ),
                    title: Text(
                      cat.localizedName,
                      style: AppTypography.bodyBold,
                    ),
                    trailing: isSelected
                        ? Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColor.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 16,
                              color: AppColor.white,
                            ),
                          )
                        : null,
                    onTap: () {
                      controller.setCategory(cat);
                      Get.back();
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
