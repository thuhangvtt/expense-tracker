import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../domain/home_controller.dart';
import '../../auth/domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../jar/presentation/jar_detail_screen.dart';

class HomeTab extends GetView<HomeController> {
  const HomeTab({super.key});

  void _showLanguagePicker(BuildContext context) {
    final languages = [
      {'locale': const Locale('vi', 'VN'), 'name': 'Tiếng Việt', 'flag': '🇻🇳'},
      {'locale': const Locale('en', 'US'), 'name': 'English', 'flag': '🇺🇸'},
    ];
    final colors = context.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Obx(() {
        final current = controller.selectedLocale.value;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'language'.tr,
                  style: AppTypography.titleBold,
                ),
                const SizedBox(height: 16),
                ...languages.map((lang) {
                  final locale = lang['locale'] as Locale;
                  final isSelected = current.languageCode == locale.languageCode;
                  return GestureDetector(
                    onTap: () {
                      controller.changeLanguage(locale);
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.primaryLight.withValues(alpha: 0.08)
                            : colors.elevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColor.primaryLight
                              : colors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(lang['flag'] as String,
                              style: AppTypography.h2),
                          const SizedBox(width: 14),
                          Text(
                            lang['name'] as String,
                            style: AppTypography.body,
                          ),
                          const Spacer(),
                          if (isSelected)
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: AppColor.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check,
                                  color: AppColor.white, size: 14),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() => Text(
                            '${'hello'.tr}, ${controller.name.value}',
                            style: AppTypography.h2,
                          )),
                    ],
                  ),
                  Obx(() {
                    final isVi =
                        controller.selectedLocale.value.languageCode == 'vi';
                    return GestureDetector(
                      onTap: () => _showLanguagePicker(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColor.primaryLight.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColor.primaryLight.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(isVi ? '🇻🇳' : '🇺🇸',
                                style: AppTypography.body),
                            const SizedBox(width: 6),
                            Text(
                              isVi ? 'VI' : 'EN',
                              style: AppTypography.bodySmallBoldPrimary,
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.expand_more,
                                size: 16, color: AppColor.primaryLight),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 24),
              _buildStatisticsCard(context),
              const SizedBox(height: 60),
              _buildJarCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJarCard(BuildContext context) {
    return Material(
      color: AppColor.transparent,
      child: InkWell(
        onTap: () {
          Get.to(() => const JarDetailScreen());
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          height: 150,
          width: 150,
          duration: const Duration(microseconds: 300),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColor.primaryLight.withValues(alpha: 0.7),
                AppColor.primaryDark.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColor.primaryLight.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'expense_jars'.tr,
            style: AppTypography.subtitleOnColor,
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(BuildContext context) {
    final auth = Get.find<AuthController>();
    final currency = auth.currentUser.value?.selectedCurrency ?? 'VND';

    return Obx(() {
      final totalIncome = controller.totalIncome.value;
      final totalExpense = controller.totalExpense.value;
      final formatter = NumberFormat.decimalPattern('en_US');

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColor.primaryLight,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColor.primaryLight.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'total_balance'.tr,
              style: AppTypography.bodySubOnColor,
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${formatter.format(totalIncome - totalExpense)} $currency',
                style: AppTypography.h1OnColor,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_downward,
                            color: AppColor.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('income'.tr,
                                style: AppTypography.bodySmallOnColor),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${formatter.format(totalIncome)} $currency',
                                style: AppTypography.bodyBoldOnColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_upward,
                            color: AppColor.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('expense'.tr,
                                style: AppTypography.bodySmallOnColor),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${formatter.format(totalExpense)} $currency',
                                style: AppTypography.bodyBoldOnColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
