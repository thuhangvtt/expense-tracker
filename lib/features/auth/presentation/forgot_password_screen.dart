import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthController authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSendReset() async {
    if (_formKey.currentState!.validate()) {
      await authController.resetPassword(_emailController.text.trim());
      setState(() => _emailSent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _emailSent
                ? _buildSuccessView(context)
                : _buildFormView(context),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(BuildContext context) {
    final colors = context.colors;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const CustomBackButton(),
          const SizedBox(height: 40),
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColor.primaryDark.withValues(alpha: .08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_reset,
                  size: 48, color: AppColor.primaryLight),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'forgot_password_title'.tr,
              style: AppTypography.h2,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'forgot_password_desc'.tr,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmallSub,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'email'.tr,
            style: AppTypography.bodySmallBold,
          ),
          const SizedBox(height: 8),
          CustomTextField(
            controller: _emailController,
            hint: 'example@email.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'email_empty'.tr;
              if (!GetUtils.isEmail(v.trim())) return 'email_invalid'.tr;
              return null;
            },
          ),
          const SizedBox(height: 36),
          Obx(() => CustomButton(
                text: 'send_reset_link'.tr,
                onPressed: _handleSendReset,
                isLoading: authController.isLoading.value,
                backgroundColor: AppColor.primaryDark,
              )),
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: () => Get.back(),
              style: TextButton.styleFrom(
                foregroundColor: colors.textSecondary,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
              ),
              child: Text(
                'back_to_login'.tr,
                style: AppTypography.bodyBold,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColor.primaryLight.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            size: 64,
            color: AppColor.primaryLight,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'email_sent_title'.tr,
          style: AppTypography.h2,
        ),
        const SizedBox(height: 16),
        Text(
          'email_sent_desc'.tr,
          textAlign: TextAlign.center,
          style: AppTypography.bodySub,
        ),
        const SizedBox(height: 48),
        CustomButton(
          text: 'back_to_login'.tr,
          onPressed: () => Get.back(),
          backgroundColor: AppColor.primaryDark,
        ),
        const SizedBox(height: 24),
        Obx(() => TextButton(
              onPressed: authController.isLoading.value
                  ? null
                  : () {
                      authController
                          .resetPassword(_emailController.text.trim());
                    },
              style: TextButton.styleFrom(
                foregroundColor: AppColor.primaryLight,
              ),
              child: Text(
                'resend'.tr,
                style: AppTypography.bodyBold,
              ),
            )),
      ],
    );
  }
}
