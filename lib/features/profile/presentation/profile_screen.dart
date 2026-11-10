import 'package:expense_tracker/features/home/domain/home_controller.dart';
import 'package:expense_tracker/features/theme/domain/theme_controller.dart';
import 'package:expense_tracker/features/translation/domain/translation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../auth/domain/auth_controller.dart';
import 'package:image_picker/image_picker.dart';
import '../../currency/presentation/currency_selection_screen.dart';

class ProfileScreen extends GetView<HomeController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final themeCtrl = Get.find<ThemeController>();
    final transCtrl = Get.find<TranslationController>();
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header gradient
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColor.primaryDark, AppColor.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'profile'.tr,
                      style: AppTypography.titleBoldOnColor,
                    ),
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: colors.card,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),),
                          builder: (ctx) => SafeArea(
                            child: Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.photo_library,
                                      color: AppColor.primaryLight),
                                  title: Text('choose_from_gallery'.tr,
                                      style: AppTypography.bodySmall),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    authController.uploadProfilePicture(
                                        ImageSource.gallery);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.camera_alt,
                                      color: AppColor.primaryLight),
                                  title: Text('take_new_photo'.tr,
                                      style: AppTypography.bodySmall),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    authController.uploadProfilePicture(
                                        ImageSource.camera);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Obx(() => Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColor.textOnColor.withValues(alpha: 0.2),
                                  border: Border.all(
                                    color: AppColor.textOnColor,
                                    width: 3,
                                  ),
                                ),
                                child: authController.currentUser.value?.photoUrl !=
                                            null &&
                                        authController
                                            .currentUser.value!.photoUrl!.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(45),
                                        child: Image.network(
                                          authController.currentUser.value!.photoUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(Icons.person,
                                                      size: 50,
                                                      color: AppColor.textOnColor),
                                        ),
                                      )
                                    : const Icon(Icons.person,
                                        size: 50, color: AppColor.textOnColor),
                              ),
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: AppColor.textOnColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt,
                                    size: 18, color: AppColor.primaryLight),
                              ),
                            ],
                          )),
                    ),
                    const SizedBox(height: 16),
                    Obx(() => Text(
                          authController.currentUser.value?.name ?? '',
                          style: AppTypography.titleBoldOnColor,
                        )),
                    const SizedBox(height: 4),
                    Obx(() => Text(
                          authController.currentUser.value?.email ?? '',
                          style: AppTypography.bodySubOnColor,
                        )),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //  Tài khoản
                    const SizedBox(height: 4),
                    _ProfileMenuItem(
                      icon: Icons.edit,
                      label: 'edit_profile'.tr,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    _ProfileMenuItem(
                      icon: Icons.lock_outline_rounded,
                      label: 'change_password'.tr,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    _ProfileMenuItem(
                      icon: Icons.monetization_on_outlined,
                      label: 'currency_unit'.tr,
                      onTap: () => Get.to(() => const CurrencySelectionScreen()),
                    ),

                    const SizedBox(height: 24),

                    //Giao diện
                    _SectionLabel(label: 'appearance'.tr),
                    const SizedBox(height: 12),

                    // Dark mode toggle
                    Obx(() => _ToggleMenuItem(
                          icon: themeCtrl.isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          label: 'dark_mode'.tr,
                          value: themeCtrl.isDark,
                          onToggle: (_) => themeCtrl.toggleTheme(),
                        )),

                    const SizedBox(height: 24),

                    //Ngôn ngữ
                    _SectionLabel(label: 'language'.tr),
                    const SizedBox(height: 12),

                    // Language selector
                    Obx(() {
                      final isVi = transCtrl.locale.value.languageCode == 'vi';
                      return _LanguageSelector(
                        currentLabel: isVi ? 'vietnamese'.tr : 'english'.tr,
                        onTap: () => _showLanguagePicker(context, transCtrl),
                      );
                    }),

                    const SizedBox(height: 40),

                    // Đăng xuất
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => authController.signOut(),
                        icon: const Icon(Icons.logout_rounded),
                        label: Text(
                          'logout'.tr,
                          style: AppTypography.buttonBold,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryDark,
                          foregroundColor: AppColor.bgDefault,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, TranslationController transCtrl) {
    final colors = context.colors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'language'.tr,
              style: AppTypography.subtitleBold,
            ),
            const SizedBox(height: 8),
            Obx(() {
              final isVi = transCtrl.locale.value.languageCode == 'vi';
              return Column(
                children: [
                  _LanguageOption(
                    flag: '🇻🇳',
                    label: 'Tiếng Việt',
                    isSelected: isVi,
                    onTap: () {
                      transCtrl.setLocale(const Locale('vi', 'VN'));
                      Navigator.pop(ctx);
                    },
                  ),
                  _LanguageOption(
                    flag: '🇺🇸',
                    label: 'English',
                    isSelected: !isVi,
                    onTap: () {
                      transCtrl.setLocale(const Locale('en', 'US'));
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

//Section label
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.captionBold,
      ),
    );
  }
}

//Toggle menu item (dark mode)
class _ToggleMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onToggle;

  const _ToggleMenuItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColor.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColor.primaryLight, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body,
              ),
            ),
            Switch(
              value: value,
              onChanged: onToggle,
              activeThumbColor: AppColor.primaryLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final String currentLabel;
  final VoidCallback onTap;

  const _LanguageSelector({required this.currentLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColor.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.language_rounded,
                    color: AppColor.primaryLight, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  currentLabel,
                  style: AppTypography.body,
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: colors.textSecondary,
                  size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(flag, style: AppTypography.h2),
      title: Text(
        label,
        style: AppTypography.bodySmall,
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppColor.primaryLight)
          : null,
      onTap: onTap,
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColor.primaryLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColor.primaryLight, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body,
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: colors.textSecondary,
                  size: 22),
            ],
          ),
        ),
      ),
    );
  }
}