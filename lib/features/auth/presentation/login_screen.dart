import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_button.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      authController.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const CustomBackButton(),
                const SizedBox(height: 32),
                Text(
                  'welcome_back'.tr,
                  style: AppTypography.h1,
                ),
                const SizedBox(height: 8),
                Text(
                  'login_desc'.tr,
                  style: AppTypography.bodySmallSub,
                ),
                const SizedBox(height: 40),
                _buildLabel('email'.tr),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _emailController,
                  hint: 'enter_email'.tr,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'email_empty'.tr;
                    }
                    if (!GetUtils.isEmail(v.trim())) {
                      return 'email_invalid'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _buildLabel('password'.tr),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _passwordController,
                  hint: 'enter_password'.tr,
                  icon: Icons.lock_outline,
                  obscure: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: colors.iconSecondary,
                      size: 20,
                    ),
                    onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'password_empty'.tr;
                    }
                    if (v.length < 6) {
                      return 'password_short'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Get.to(() => const ForgotPasswordScreen()),
                    child: Text(
                      'forgot_password'.tr,
                      style: AppTypography.bodySmallPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                Obx(() => CustomButton(
                      text: 'login'.tr,
                      onPressed: _handleLogin,
                      isLoading: authController.isLoading.value,
                      backgroundColor: AppColor.primaryDark,
                    )),
                const SizedBox(height: 32),
                Center(
                  child: GestureDetector(
                    onTap: () => Get.off(() => const RegisterScreen()),
                    child: RichText(
                      text: TextSpan(
                        text: 'no_account'.tr,
                        style: AppTypography.bodySmallSub,
                        children: [
                          TextSpan(
                            text: 'register_now'.tr,
                            style: AppTypography.bodySmallPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) => Text(
        label,
        style: AppTypography.bodySmallBold,
      );
}
