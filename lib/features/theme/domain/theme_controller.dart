import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _themePrefKey = 'is_dark_mode';

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxBool isLoading = false.obs;

  bool get isDark => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_themePrefKey)) {
        final isDarkMode = prefs.getBool(_themePrefKey) ?? false;
        themeMode.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
      } else {
        themeMode.value = ThemeMode.system;
      }
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi tải theme: ${e.message}\n$stackTrace', isError: true);
      themeMode.value = ThemeMode.system;
    } catch (e, stackTrace) {
      Get.log('Lỗi không xác định khi tải theme: $e\n$stackTrace', isError: true);
      themeMode.value = ThemeMode.system;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleTheme() async {
    final nextIsDark = !isDark;
    isLoading.value = true;
    try {
      themeMode.value = nextIsDark ? ThemeMode.dark : ThemeMode.light;
      Get.changeThemeMode(themeMode.value);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themePrefKey, nextIsDark);
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi đổi theme: ${e.message}\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_theme_toggle'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khi đổi theme: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_theme_toggle'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    isLoading.value = true;
    try {
      themeMode.value = mode;
      Get.changeThemeMode(mode);

      final prefs = await SharedPreferences.getInstance();
      if (mode == ThemeMode.system) {
        await prefs.remove(_themePrefKey);
      } else {
        await prefs.setBool(_themePrefKey, mode == ThemeMode.dark);
      }
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi thiết lập theme: ${e.message}\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_theme_toggle'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khi thiết lập theme: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_theme_toggle'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
