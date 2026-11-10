import 'package:expense_tracker/features/statistic/presentation/dashboard_screen.dart';
import 'package:expense_tracker/features/profile/presentation/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:expense_tracker/widgets/app_theme.dart';
import 'package:get/get.dart';
import '../domain/home_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../core/models/category.dart';
import '../../transaction/domain/transaction_controller.dart';
import '../../transaction/data/repository/transaction_repository_impl.dart';
import '../../jar/domain/jar_controller.dart';
import '../../jar/data/repository/jar_repository_impl.dart';
import 'home_screen.dart';
import '../../transaction/presentation/add_transaction_bottom_sheet.dart';
import '../../transaction/presentation/history_transaction_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.put(HomeController());

    // Controller chính dùng cho Dashboard & History — không bao giờ bị xóa
    final mainTxController = Get.put(
      TransactionController(
        initialType: TransactionType.expense,
        repository: TransactionRepositoryImpl(),
      ),
      tag: 'main',
    );
    // Tải dữ liệu lần đầu
    if (mainTxController.transactions.isEmpty) {
      mainTxController.refreshTransactions();
    }

    final List<Widget> pages = [
      const HomeTab(),
      const HistoryTransactionScreen(),
      const DashboardScreen(),
      const ProfileScreen(),
    ];

    return Obx(() {
      return Scaffold(
        body: pages[homeController.currentIndex.value],
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Tạo controller tạm thời riêng chỉ để thêm giao dịch
            final addController = TransactionController(
              initialType: TransactionType.expense,
              repository: TransactionRepositoryImpl(),
            );
            // onInit không được gọi tự động vì không dùng Get.put
            addController.loadDefaultCurrency();
            final jarController = Get.isRegistered<JarController>()
                ? Get.find<JarController>()
                : Get.put(JarController(repository: JarRepositoryImpl()));
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: AppColor.transparent,
              builder: (ctx) => AddTransactionBottomSheet(
                controller: addController,
                jarController: jarController,
              ),
            ).then((_) {
              // Sau khi thêm xong, refresh lại data
              mainTxController.refreshTransactions();
            });
          },
          backgroundColor: AppColor.primaryLight,
          foregroundColor: AppColor.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 32),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: _BottomNavBar(controller: homeController),
      );
    });
  }
}

class _BottomNavBar extends StatelessWidget {
  final HomeController controller;

  const _BottomNavBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Obx(() {
      final currentIndex = controller.currentIndex.value;
      return BottomAppBar(
        color: colors.card,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        elevation: 20,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'home'.tr,
                  isSelected: currentIndex == 0,
                  onTap: () => controller.changeTab(0),
                ),
                const SizedBox(width: 8),
                _NavItem(
                  icon: Icons.add_card_outlined,
                  label: 'transaction_book'.tr,
                  isSelected: currentIndex == 1,
                  onTap: () => controller.changeTab(1),
                ),
              ],
            ),
            Row(
              children: [
                _NavItem(
                  icon: Icons.pie_chart_outline,
                  label: 'statistics'.tr,
                  isSelected: currentIndex == 2,
                  onTap: () => controller.changeTab(2),
                ),
                const SizedBox(width: 8),
                _NavItem(
                  icon: Icons.settings_applications_sharp,
                  label: 'settings'.tr,
                  isSelected: currentIndex == 3,
                  onTap: () => controller.changeTab(3),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedColor = AppColor.primaryLight;
    final unselectedColor = colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedColor.withValues(alpha: .1)
              : AppColor.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                size: 26,
                color: isSelected ? selectedColor : unselectedColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: isSelected
                  ? AppTypography.tinyBoldPrimary
                  : AppTypography.tiny,
            ),
          ],
        ),
      ),
    );
  }
}
