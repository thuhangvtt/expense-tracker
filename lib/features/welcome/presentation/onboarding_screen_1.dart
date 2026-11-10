import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import 'onboarding_screen_2.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final features = [
      _FeatureItem(icon: Icons.bar_chart_rounded, label: 'statistics'.tr),
      _FeatureItem(icon: Icons.credit_card_outlined, label: 'expense'.tr),
      _FeatureItem(icon: Icons.savings_outlined, label: 'savings'.tr),
      _FeatureItem(icon: Icons.account_balance_wallet_outlined, label: 'budget'.tr),
      _FeatureItem(icon: Icons.receipt_long_outlined, label: 'reports'.tr),
      _FeatureItem(icon: Icons.trending_up_rounded, label: 'investments'.tr),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Back button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(
                  Icons.arrow_back,
                  size: 24,
                  color: colors.textPrimary,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Text(
                'onboarding_1_title'.tr,
                style: AppTypography.h2,
              ),

              const SizedBox(height: 10),

              Text(
                'onboarding_1_desc'.tr,
                style: AppTypography.bodySmallSub,
              ),

              const SizedBox(height: 32),

              // Grid
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: features.length,
                  itemBuilder: (context, index) {
                    final item = features[index];
                    final isDarkCard = index == 1 || index == 2;
                    final bgColor = isDarkCard ? AppColor.primaryDark : AppColor.primaryLight;
                    return _FeatureCard(item: item, bgColor: bgColor);
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Next button
              SizedBox(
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
                        builder: (_) => const OnboardingScreen2(),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'continue_label'.tr,
                        style: AppTypography.button,
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: AppColor.white, size: 20),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem {
  final IconData icon;
  final String label;
  const _FeatureItem({required this.icon, required this.label});
}

class _FeatureCard extends StatelessWidget {
  final _FeatureItem item;
  final Color bgColor;

  const _FeatureCard({required this.item, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: AppColor.white, size: 32),
          const SizedBox(height: 10),
          Text(
            item.label,
            style: AppTypography.captionBoldOnColor,
          ),
        ],
      ),
    );
  }
}
