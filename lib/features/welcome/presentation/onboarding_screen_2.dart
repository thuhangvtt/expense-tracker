import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../auth/presentation/login_screen.dart';

class OnboardingScreen2 extends StatelessWidget {
  const OnboardingScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final categories = [
      _CategoryItem(icon: Icons.restaurant_outlined, label: 'category_food'.tr),
      _CategoryItem(icon: Icons.shopping_bag_outlined, label: 'category_shopping'.tr),
      _CategoryItem(icon: Icons.receipt_outlined, label: 'bills_utilities'.tr),
      _CategoryItem(icon: Icons.movie_outlined, label: 'entertainment'.tr),
      _CategoryItem(icon: Icons.local_hospital_outlined, label: 'health'.tr),
      _CategoryItem(icon: Icons.directions_car_outlined, label: 'category_transport'.tr),
      _CategoryItem(icon: Icons.swap_horiz_rounded, label: 'transfer'.tr),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: colors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'categories'.tr,
                    style: AppTypography.subtitleBold,
                  ),
                ],
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'onboarding_2_title'.tr,
                style: AppTypography.h2,
              ),
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'onboarding_2_desc'.tr,
                style: AppTypography.bodySmallSub,
              ),
            ),

            const SizedBox(height: 24),

            // Category list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _CategoryTile(item: categories[index]);
                },
              ),
            ),

            const SizedBox(height: 16),

            // Get started button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'start_now'.tr,
                        style: AppTypography.buttonBold,
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: AppColor.textOnColor, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem {
  final IconData icon;
  final String label;
  const _CategoryItem({required this.icon, required this.label});
}

class _CategoryTile extends StatelessWidget {
  final _CategoryItem item;
  const _CategoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: AppColor.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Icon(item.icon, color: AppColor.textOnColor, size: 22),
          const SizedBox(width: 14),
          Text(
            item.label,
            style: AppTypography.bodyOnColor,
          ),
        ],
      ),
    );
  }
}
