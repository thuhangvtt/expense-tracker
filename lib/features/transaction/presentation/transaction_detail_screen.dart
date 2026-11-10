import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/models/category.dart';
import '../../../core/models/transaction.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';

class TransactionDetailScreen extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isExpense = transaction.type == TransactionType.expense;
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome
        ? AppColor.primaryLight
        : isExpense
            ? AppColor.error
            : AppColor.info;
    final amountSign = isIncome ? '+' : isExpense ? '-' : '↔';
    final formatter = NumberFormat('#,###');
    final dateStr = DateFormat('EEEE, dd MMMM yyyy', Get.locale?.toString())
        .format(transaction.date);
    final timeStr = DateFormat('HH:mm').format(transaction.date);

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Header gradient background
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isIncome
                    ? [AppColor.primaryLight, AppColor.successDark]
                    : isExpense
                        ? [AppColor.error, AppColor.errorDark]
                        : [AppColor.info, AppColor.infoDark],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // AppBar row
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColor.textOnColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColor.textOnColor,
                            size: 20,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'transaction_detail'.tr,
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitleOnColor,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Amount Hero
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColor.textOnColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        transaction.category.icon,
                        color: AppColor.textOnColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$amountSign${formatter.format(transaction.baseAmount)} ${transaction.baseCurrency}',
                      style: AppTypography.h1OnColor,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColor.overlayDark,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        transaction.category.localizedName,
                        style: AppTypography.bodySmallOnColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Detail Card
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow,
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                icon: Icons.calendar_today_rounded,
                                iconColor: AppColor.accentPurple,
                                label: 'date'.tr,
                                value: dateStr,
                              ),
                              const _Divider(),
                              _DetailRow(
                                icon: Icons.access_time_rounded,
                                iconColor: AppColor.accentCyan,
                                label: 'time'.tr,
                                value: timeStr,
                              ),
                              const _Divider(),
                              _DetailRow(
                                icon: Icons.swap_vert_rounded,
                                iconColor: amountColor,
                                label: 'type'.tr,
                                value: isIncome
                                    ? 'income'.tr
                                    : isExpense
                                        ? 'expense'.tr
                                        : 'transfer'.tr,
                                valueColor: amountColor,
                              ),
                              const _Divider(),
                              _DetailRow(
                                icon: Icons.currency_exchange_rounded,
                                iconColor: AppColor.accentOrange,
                                label: 'original_amount'.tr,
                                value:
                                    '${formatter.format(transaction.amount)} ${transaction.currencyCode}',
                              ),
                              const _Divider(),
                              _DetailRow(
                                icon: Icons.account_balance_wallet_rounded,
                                iconColor: AppColor.primaryLight,
                                label: 'converted_amount'.tr,
                                value:
                                    '${formatter.format(transaction.baseAmount)} ${transaction.baseCurrency}',
                                valueColor: amountColor,
                                valueBold: true,
                              ),
                            ],
                          ),
                        ),
                        // Note Card
                        if (transaction.note.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colors.card,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.shadow,
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColor.warningSurface,
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.sticky_note_2_rounded,
                                        color: AppColor.warning,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'note'.tr,
                                      style: AppTypography.bodyBold,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  transaction.note,
                                  style: AppTypography.bodySub,
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmallSub,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                color: valueColor,
                fontWeight: valueBold ? FontWeight.bold : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        height: 1,
        color: colors.divider,
      ),
    );
  }
}
