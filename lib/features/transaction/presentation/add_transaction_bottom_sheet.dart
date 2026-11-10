import 'package:expense_tracker/features/jar/domain/jar_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../core/models/category.dart';
import '../domain/transaction_controller.dart';
import '../../currency/domain/currency_controller.dart';
import '../../currency/data/repository/currency_repository_impl.dart';
import '../../../core/utils/currency_input_formatter.dart';
import 'category_selection_bottom_sheet.dart';

class AddTransactionBottomSheet extends StatelessWidget {
  final TransactionController controller;
  final JarController jarController;

  const AddTransactionBottomSheet({
    super.key,
    required this.controller,
    required this.jarController,
  });

  Color _getActiveColor(TransactionType type) {
    switch (type) {
      case TransactionType.expense:
        return AppColor.error;
      case TransactionType.income:
        return AppColor.primaryLight;
      case TransactionType.transfer:
        return AppColor.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 8),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  'add_transaction'.tr,
                  style: AppTypography.titleBold,
                ),
                const SizedBox(width: 36),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  // Type Selector Tabs
                  _buildTypeSelector(context),
                  const SizedBox(height: 16),

                  // Hero Amount Card
                  _buildAmountCard(context),
                  const SizedBox(height: 16),

                  // Transaction Detail Group (Jar & Category)
                  _buildDetailCard(context),
                  const SizedBox(height: 16),

                  // Note & Date Group
                  _buildExtraInfoCard(context),
                  const SizedBox(height: 24),

                  // Save Button
                  _buildSaveButton(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Segmented Type Selector
  Widget _buildTypeSelector(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(4),
      child: Obx(() {
        final currentType = controller.selectedType.value;
        return Row(
          children: [
            _buildTypeTab(
              context: context,
              label: 'expense'.tr,
              type: TransactionType.expense,
              currentType: currentType,
              icon: Icons.arrow_upward_rounded,
              activeColor: AppColor.error,
            ),
            _buildTypeTab(
              context: context,
              label: 'income'.tr,
              type: TransactionType.income,
              currentType: currentType,
              icon: Icons.arrow_downward_rounded,
              activeColor: AppColor.primaryLight,
            ),
            _buildTypeTab(
              context: context,
              label: 'debt_loan'.tr,
              type: TransactionType.transfer,
              currentType: currentType,
              icon: Icons.swap_horiz_rounded,
              activeColor: AppColor.info,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTypeTab({
    required BuildContext context,
    required String label,
    required TransactionType type,
    required TransactionType currentType,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = type == currentType;
    final colors = context.colors;

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.setType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? colors.card : AppColor.transparent,
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? Border.all(color: activeColor.withValues(alpha: 0.3), width: 1.2)
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? activeColor : colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: isSelected
                    ? (type == TransactionType.expense
                        ? AppTypography.bodySmallBoldError
                        : type == TransactionType.income
                            ? AppTypography.bodySmallBoldPrimary
                            : AppTypography.bodySmallBoldInfo)
                    : AppTypography.bodySmallSub,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hero Amount Card
  Widget _buildAmountCard(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      final activeColor = _getActiveColor(controller.selectedType.value);
      final isExpense = controller.selectedType.value == TransactionType.expense;
      final isIncome = controller.selectedType.value == TransactionType.income;
      final sign = isIncome ? '+' : isExpense ? '-' : '';

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: activeColor.withValues(alpha: 0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: activeColor.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: activeColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.account_balance_wallet_rounded,
                          size: 14, color: activeColor),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'amount'.tr,
                      style: AppTypography.captionBold,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _showCurrencyPicker(context),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: activeColor.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.selectedCurrencyCode.value,
                          style: AppTypography.captionBold
                              .copyWith(color: activeColor),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: activeColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Big input field with sign
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  sign,
                  style: AppTypography.h1.copyWith(color: activeColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      CurrencyInputFormatter(
                          currencyCode: controller.selectedCurrencyCode.value),
                    ],
                    style: AppTypography.h1.copyWith(
                      color: activeColor,
                      letterSpacing: -0.5,
                    ),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: AppTypography.h1.copyWith(
                        color: activeColor.withValues(alpha: 0.3),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onChanged: (val) {
                      String raw = val.replaceAll(',', '');
                      double? amount = double.tryParse(raw);
                      if (amount != null) {
                        controller.setAmount(amount);
                      }
                    },
                  ),
                ),
              ],
            ),
            Obx(() {
              if (controller.amountError.value.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 14, color: AppColor.error),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          controller.amountError.value,
                          style: AppTypography.captionError,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      );
    });
  }

  Widget _buildDetailCard(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Obx(() {
            if (controller.selectedType.value != TransactionType.expense) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                _buildJarItem(context),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colors.divider,
                ),
              ],
            );
          }),
          // Category selector
          _buildCategoryItem(context),
        ],
      ),
    );
  }

  Widget _buildJarItem(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: () {
        if (jarController.jars.isEmpty) {
          Get.snackbar('notice'.tr, 'no_jars_created'.tr);
          return;
        }
        _showJarSelectionBottomSheet(context);
      },
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Obx(() {
              final jarId = controller.selectedJarId.value;
              final jar = jarId != null
                  ? jarController.jars.firstWhereOrNull((j) => j.id == jarId)
                  : null;
              return Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: jar != null
                      ? AppColor.primaryLight.withValues(alpha: 0.15)
                      : colors.elevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  jar != null
                      ? IconData(
                          jar.iconCodePoint ?? Icons.savings_rounded.codePoint,
                          fontFamily: 'MaterialIcons')
                      : Icons.savings_outlined,
                  color: jar != null
                      ? AppColor.primaryLight
                      : colors.iconSecondary,
                  size: 22,
                ),
              );
            }),
            const SizedBox(width: 14),
            Expanded(
              child: Obx(() {
                final jarId = controller.selectedJarId.value;
                final jar = jarId != null
                    ? jarController.jars.firstWhereOrNull((j) => j.id == jarId)
                    : null;
                return Text(
                  jar?.name ?? 'select_jar'.tr,
                  style: jar != null
                      ? AppTypography.bodyBold
                      : AppTypography.bodySub,
                );
              }),
            ),
            Obx(() {
              final jarId = controller.selectedJarId.value;
              if (jarId != null) {
                return GestureDetector(
                  onTap: () => controller.setJar(null),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: colors.iconSecondary,
                    ),
                  ),
                );
              }
              return Icon(
                Icons.chevron_right_rounded,
                color: colors.iconSecondary,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            Get.bottomSheet(
                CategorySelectionBottomSheet(controller: controller));
          },
          borderRadius: BorderRadius.vertical(
            top: controller.selectedType.value != TransactionType.expense
                ? const Radius.circular(22)
                : Radius.zero,
            bottom: const Radius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Obx(() {
                  final cat = controller.selectedCategory.value;
                  return Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: cat != null
                          ? cat.color.withValues(alpha: 0.15)
                          : colors.elevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      cat?.icon ?? Icons.category_outlined,
                      color: cat?.color ?? colors.iconSecondary,
                      size: 22,
                    ),
                  );
                }),
                const SizedBox(width: 14),
                Expanded(
                  child: Obx(() {
                    final cat = controller.selectedCategory.value;
                    return Text(
                      cat?.localizedName ?? 'select_category'.tr,
                      style: cat != null
                          ? AppTypography.bodyBold
                          : AppTypography.bodySub,
                    );
                  }),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.iconSecondary,
                ),
              ],
            ),
          ),
        ),
        Obx(() {
          if (controller.categoryError.value.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 14, color: AppColor.error),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      controller.categoryError.value,
                      style: AppTypography.captionError,
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  // Note and Date Group
  Widget _buildExtraInfoCard(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Note Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.edit_note_rounded,
                    color: colors.iconSecondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TextField(
                    maxLines: 2,
                    style: AppTypography.body,
                    decoration: InputDecoration(
                      hintText: 'note'.tr,
                      hintStyle: AppTypography.bodySmallHint,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) => controller.setNote(val),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: colors.divider,
          ),

          // Date Selector
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: controller.selectedDate.value,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: AppColor.primaryLight,
                        onPrimary: AppColor.white,
                        surface: colors.card,
                        onSurface: colors.textPrimary,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                controller.setDate(date);
              }
            },
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(22)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColor.primaryLight.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColor.primaryLight,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Obx(() => Text(
                          DateFormat('EEEE, dd/MM/yyyy', Get.locale?.toString())
                              .format(controller.selectedDate.value),
                          style: AppTypography.bodyBold,
                        )),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.iconSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Save Button
  Widget _buildSaveButton() {
    return Obx(() {
      final isLoading = controller.isLoading.value;

      return Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: AppColor.primaryLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: AppColor.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isLoading
                ? null
                : () async {
                    final success = await controller.saveTransaction();
                    if (success) {
                      Get.back();
                      Future.delayed(
                        const Duration(milliseconds: 300),
                        () => Get.snackbar(
                          'success'.tr,
                          'transaction_saved'.tr,
                          snackPosition: SnackPosition.BOTTOM,
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    }
                  },
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColor.white,
                      ),
                    )
                  : Text(
                      'save'.tr,
                      style: AppTypography.buttonBoldOnColor,
                    ),
            ),
          ),
        ),
      );
    });
  }

  // Currency Picker BottomSheet
  void _showCurrencyPicker(BuildContext context) {
    final currencyController = Get.put(CurrencyController(
      repository: CurrencyRepositoryImpl(),
    ));
    currencyController.filterCurrencies('');
    final colors = context.colors;

    Get.bottomSheet(
      Container(
        height: context.height * 0.72,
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
              'select_currency'.tr,
              style: AppTypography.titleBold,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: CustomTextField(
                onChanged: currencyController.filterCurrencies,
                hint: 'search_hint'.tr,
                icon: Icons.search,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                if (currencyController.isLoading.value &&
                    currencyController.currencies.isEmpty) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppColor.primaryLight),
                  );
                }
                final list = currencyController.filteredCurrencies;
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'no_currency_found'.tr,
                      style: AppTypography.bodySmallSub,
                    ),
                  );
                }
                return ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: list.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: colors.divider,
                  ),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final isSelected =
                        item.code == controller.selectedCurrencyCode.value;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.flagUrl,
                          width: 42,
                          height: 30,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: 42,
                            height: 30,
                            color: colors.elevated,
                            child: Icon(
                              Icons.flag_outlined,
                              color: colors.iconSecondary,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: AppTypography.bodyBold,
                      ),
                      subtitle: Text(
                        '${item.code} - ${item.symbol}',
                        style: AppTypography.captionSub,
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
                        controller.setCurrency(item.code);
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Jar Picker BottomSheet
  void _showJarSelectionBottomSheet(BuildContext context) {
    final colors = context.colors;

    Get.bottomSheet(
      Container(
        height: context.height * 0.55,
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
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                'select_jar_title'.tr,
                style: AppTypography.titleBold,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: jarController.jars.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final jar = jarController.jars[index];
                  final isSelected = jar.id == controller.selectedJarId.value;
                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColor.primaryLight.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        IconData(
                            // ignore: non_const_argument_for_const_parameter
                            jar.iconCodePoint ?? Icons.savings_rounded.codePoint,
                            fontFamily: 'MaterialIcons'),
                        color: AppColor.primaryLight,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      jar.name,
                      style: AppTypography.bodyBold,
                    ),
                    subtitle: Text(
                      '${jar.durationDays} ${'days'.tr}',
                      style: AppTypography.captionSub,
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
                      controller.setJar(jar.id);
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
