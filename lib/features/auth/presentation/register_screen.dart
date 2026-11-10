import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_button.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      authController.register(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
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
                  'create_account'.tr,
                  style: AppTypography.h1,
                ),
                const SizedBox(height: 8),
                Text(
                  'register_desc'.tr,
                  style: AppTypography.bodySmallSub,
                ),
                const SizedBox(height: 36),
                _buildLabel('fullname'.tr),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameController,
                  hint: 'enter_fullname'.tr,
                  icon: Icons.person_outline,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'fullname_empty'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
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
                const SizedBox(height: 18),
                _buildLabel('password'.tr),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _passwordController,
                  hint: 'password_short'.tr,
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
                const SizedBox(height: 18),
                _buildLabel('confirm_password'.tr),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _confirmPasswordController,
                  hint: 'confirm_password'.tr,
                  icon: Icons.lock_outline,
                  obscure: _obscureConfirm,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: colors.iconSecondary,
                      size: 20,
                    ),
                    onPressed: () => setState(
                        () => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'confirm_password_empty'.tr;
                    }
                    if (v != _passwordController.text) {
                      return 'confirm_password_match'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                Obx(() => CustomButton(
                      text: 'register'.tr,
                      onPressed: _handleRegister,
                      isLoading: authController.isLoading.value,
                      backgroundColor: AppColor.primaryDark,
                    )),
                const SizedBox(height: 32),
                Center(
                  child: GestureDetector(
                    onTap: () => Get.off(() => const LoginScreen()),
                    child: RichText(
                      text: TextSpan(
                        text: 'have_account'.tr,
                        style: AppTypography.bodySmallSub,
                        children: [
                          TextSpan(
                            text: 'login_now'.tr,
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
