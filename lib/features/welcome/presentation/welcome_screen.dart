import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import 'onboarding_screen_1.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),

              // Logo icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColor.primaryDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: AppColor.textOnColor,
                  size: 28,
                ),
              ),

              const SizedBox(height: 40),

              // Illustration
              Center(child: _buildIllustration(context)),

              const SizedBox(height: 80),

              // Title
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'welcome_title_1'.tr,
                      style: AppTypography.logo.copyWith(color: colors.textPrimary),
                    ),
                    TextSpan(
                      text: 'welcome_title_2'.tr,
                      style: AppTypography.logoLight,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Text(
                'welcome_desc'.tr,
                style: AppTypography.bodySmallSub,
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryDark,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OnboardingScreen1(),
                      ),
                    );
                  },
                  child: Text(
                    'start_now'.tr,
                    style: AppTypography.buttonOnColor,
                  ),
                ),
              ),
              const SizedBox(height: 35),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 260,
      height: 240,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColor.primaryLight.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColor.primaryDark.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 190,
                height: 110,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColor.primaryDark, AppColor.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.credit_card,
                        color: AppColor.textOnColorSecondary, size: 24),
                    const Spacer(),
                    Text(
                      '**** **** **** 4242',
                      style: AppTypography.captionOnColor,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Nguyen Van A',
                            style: AppTypography.tinySubOnColor),
                        Text('12/27',
                            style: AppTypography.tinySubOnColor),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatChip(Icons.trending_up, '+12%', AppColor.success),
                  const SizedBox(width: 8),
                  _buildStatChip(
                      Icons.trending_down, '-5%', AppColor.error),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: AppTypography.captionBoldPrimary),
        ],
      ),
    );
  }
}