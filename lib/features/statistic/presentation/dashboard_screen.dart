import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:expense_tracker/widgets/app_theme.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../transaction/domain/transaction_controller.dart';
import '../../auth/domain/auth_controller.dart';
import '../../../core/models/category.dart';
import '../../../widgets/app_color.dart';
import '../../../core/constants/default_categories.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TransactionController transactionController;

  @override
  void initState() {
    super.initState();
    transactionController = Get.find<TransactionController>(tag: 'main');
    transactionController.loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: AppColor.primaryLight,
        foregroundColor: AppColor.white,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios, color: AppColor.white),
        ),
        title: Text(
          'dashboard_title'.tr,
          style: AppTypography.subtitleBoldOnColor,
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Bộ lọc loại giao dịch
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _buildTypeFilter(context),
            ),
            // Bộ lọc thời gian
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _buildPeriodFilter(context),
            ),
            const SizedBox(height: 8),
            Divider(color: colors.divider),
            Obx(() {
              final userCurrency = auth.currentUser.value?.selectedCurrency ?? 'VND';
              if (transactionController.isDashboardLoading.value) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppColor.primaryLight),
                        const SizedBox(height: 14),
                        Text(
                          'loading_data'.tr,
                          style: AppTypography.bodySmallSub,
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (transactionController.dashboardTransactions.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.pie_chart_outline_rounded,
                          size: 56,
                          color: colors.textHint,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'no_data_for_period'.tr,
                          style: AppTypography.bodySmallSub,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildPieChart(),
                  ),
                  Divider(color: colors.divider),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildCategoryDetail(userCurrency),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // Bộ lọc loại giao dịch
  Widget _buildTypeFilter(BuildContext context) {
    final colors = context.colors;
    return Obx(() {
      final isExpense =
          transactionController.selectedDashboardType.value == TransactionType.expense;
      return Container(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () =>
                    transactionController.setDashboardType(TransactionType.expense),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isExpense ? AppColor.primaryLight : AppColor.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'expense'.tr,
                      style: isExpense
                          ? AppTypography.bodySmallBoldOnColor
                          : AppTypography.bodySmallBold,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () =>
                    transactionController.setDashboardType(TransactionType.income),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: !isExpense ? AppColor.primaryLight : AppColor.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'income'.tr,
                      style: !isExpense
                          ? AppTypography.bodySmallBoldOnColor
                          : AppTypography.bodySmallBold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPeriodFilter(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _periodButton(context, '1_day_label'.tr, '1_day')),
        const SizedBox(width: 6),
        Expanded(child: _periodButton(context, '1_week_label'.tr, '1_week')),
        const SizedBox(width: 6),
        Expanded(child: _periodButton(context, '1_month_label'.tr, '1_month')),
        const SizedBox(width: 6),
        Expanded(child: _periodButton(context, '6_months_label'.tr, '6_months')),
      ],
    );
  }

  // Nút period
  Widget _periodButton(BuildContext context, String label, String period) {
    final colors = context.colors;
    return Obx(() {
      final isSelected = transactionController.selectedPeriod.value == period;
      return OutlinedButton(
        onPressed: () => transactionController.setPeriod(period),
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected
              ? AppColor.primaryLight
              : colors.card,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: BorderSide(
            color: isSelected
                ? AppColor.primaryLight
                : colors.border,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(
          label,
          style: isSelected ? AppTypography.captionOnColor : AppTypography.caption,
        ),
      );
    });
  }

  // Biểu đồ tròn
  Widget _buildPieChart() {
    final categoryData = transactionController
        .calculateByCategory(transactionController.dashboardTransactions);

    final totalAmount = categoryData.values.reduce((a, b) => a + b);
    final List<PieChartSectionData> sections = [];
    int smallIndex = 0;

    categoryData.forEach((category, amount) {
      final percentage = (amount / totalAmount * 100);
      final isSmall = percentage < 7;
      final offset = isSmall ? (1.2 + (smallIndex % 3) * 0.3) : 0.5;

      sections.add(
        PieChartSectionData(
          value: amount,
          title: '${percentage.toStringAsFixed(1)}%',
          showTitle: true,
          titlePositionPercentageOffset: offset,
          color: _getCategoryColor(category),
          radius: 65,
          titleStyle: AppTypography.tinyBoldOnColor,
        ),
      );

      if (isSmall) smallIndex++;
    });

    return SizedBox(
      height: 300,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 50,
          sectionsSpace: 2,
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  // Danh sách chi tiết
  Widget _buildCategoryDetail(String userCurrency) {
    final type = transactionController.selectedDashboardType.value;
    final isExpense = type == TransactionType.expense;

    final categoryData = transactionController
        .calculateByCategory(transactionController.dashboardTransactions);

    final totalAmount = categoryData.values.reduce((a, b) => a + b);
    final formatter = NumberFormat.decimalPattern('en_US');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isExpense ? 'expense_by_category'.tr : 'income_by_category'.tr,
          style: AppTypography.subtitleBold,
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categoryData.length,
          itemBuilder: (context, index) {
            final categoryName = categoryData.keys.elementAt(index);
            final amount = categoryData.values.elementAt(index);
            final percentage = (amount / totalAmount * 100);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              leading: CircleAvatar(
                backgroundColor: _getCategoryColor(categoryName),
              ),
              title: Text(
                CategoryModel.localizeName(categoryName),
                style: AppTypography.bodyBold,
              ),
              subtitle: Text(
                '${percentage.toStringAsFixed(1)}%',
                style: AppTypography.bodySmallSub,
              ),
              trailing: Text(
                '${formatter.format(amount)} $userCurrency',
                style: AppTypography.bodyBold,
              ),
            );
          },
        ),
      ],
    );
  }

  // Lấy màu category
  Color _getCategoryColor(String categoryName) {
    final category = [
      ...DefaultCategories.expenseCategories,
      ...DefaultCategories.incomeCategories
    ].firstWhereOrNull((cat) => cat.name == categoryName);

    if (category != null) {
      return Color(int.parse(category.colorHex.replaceFirst('#', '0xff')));
    }
    return AppColor.textSecondary;
  }
}