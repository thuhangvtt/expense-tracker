import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:expense_tracker/widgets/app_theme.dart';
import 'package:expense_tracker/features/home/presentation/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../domain/currency_controller.dart';
import '../../../core/models/currency.dart';
import '../../../widgets/app_color.dart';

import '../data/repository/currency_repository_impl.dart';

class CurrencySelectionScreen extends StatefulWidget {
  const CurrencySelectionScreen({super.key});

  @override
  State<CurrencySelectionScreen> createState() => _CurrencySelectionScreenState();
}

class _CurrencySelectionScreenState extends State<CurrencySelectionScreen> {
  late final CurrencyController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(CurrencyController(
      repository: CurrencyRepositoryImpl(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'select_currency_screen_title'.tr,
              style: AppTypography.subtitleBoldOnColor,
            ),
            const SizedBox(height: 4),
            Text(
              'select_currency_screen_desc'.tr,
              style: AppTypography.captionSubOnColor,
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: AppColor.primaryLight,
        elevation: 0,
        surfaceTintColor: AppColor.transparent,
        foregroundColor: AppColor.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Obx(() {
                if (controller.isLoading.value && controller.currencies.isEmpty) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      child: const CircularProgressIndicator(color: AppColor.primaryLight),
                    ),
                  );
                }

                final Currency? selected = controller.selectedCurrency;
                if (selected == null) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(color: AppColor.primaryLight),
                    ),
                  );
                }

                return Container(
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow,
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                        color: colors.border,
                        width: 1.2),
                  ),
                  child: Material(
                    color: AppColor.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showCurrencyBottomSheet(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                selected.flagUrl,
                                width: 48,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 48,
                                  height: 36,
                                  color: colors.elevated,
                                  child: Icon(Icons.flag_outlined,
                                      color: colors.textHint),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selected.name,
                                    style: AppTypography.bodyBold,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${selected.code} - ${selected.symbol}',
                                    style: AppTypography.captionSub,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'edit'.tr.toUpperCase(),
                              style: AppTypography.bodyBoldPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const MainScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryLight,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'confirm'.tr,
                    style: AppTypography.buttonBold,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyBottomSheet(BuildContext context) {
    controller.filterCurrencies('');
    final colors = context.colors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                children: [
                  const Spacer(),
                  Text(
                    'currency_unit'.tr,
                    style: AppTypography.subtitleBold,
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'close'.tr,
                        style: AppTypography.bodySmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: TextField(
                onChanged: controller.filterCurrencies,
                style: AppTypography.body,
                decoration: InputDecoration(
                  hintText: 'search_hint'.tr,
                  hintStyle: AppTypography.bodySmallHint,
                  prefixIcon: Icon(Icons.search,
                      color: colors.textHint),
                  filled: true,
                  fillColor: colors.elevated,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColor.primaryLight, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.currencies.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: AppColor.primaryLight));
                }
                if (controller.filteredCurrencies.isEmpty) {
                  return Center(
                    child: Text(
                      'no_currency_found'.tr,
                      style: AppTypography.bodyHint,
                    ),
                  );
                }

                final selectedCode = controller.selectedCurrency?.code ?? 'VND';

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  itemCount: controller.filteredCurrencies.length,
                  itemBuilder: (context, index) {
                    final Currency item = controller.filteredCurrencies[index];
                    final isSelected = item.code == selectedCode;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: InkWell(
                        onTap: () {
                          controller.selectCurrency(item);
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  item.flagUrl,
                                  width: 44,
                                  height: 32,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 44,
                                    height: 32,
                                    color: colors.elevated,
                                    child: Icon(Icons.flag_outlined,
                                        color: colors.textHint),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: isSelected
                                          ? AppTypography.bodyBold
                                          : AppTypography.body,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.code} - ${item.symbol}',
                                      style: AppTypography.captionHint,
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColor.primaryLight,
                                  size: 22,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}