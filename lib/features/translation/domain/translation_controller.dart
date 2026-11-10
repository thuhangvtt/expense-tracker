import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationController extends GetxController {
  static const String _languageCodeKey = 'language_code';
  static const String _countryCodeKey = 'country_code';

  final Rx<Locale> locale = const Locale('vi', 'VN').obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    isLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_languageCodeKey);
      final countryCode = prefs.getString(_countryCodeKey);

      if (languageCode != null) {
        locale.value = Locale(languageCode, countryCode ?? '');
      } else {
        final deviceLocale = Get.deviceLocale;
        if (deviceLocale != null &&
            (deviceLocale.languageCode == 'en' ||
                deviceLocale.languageCode == 'vi')) {
          locale.value = deviceLocale;
        } else {
          locale.value = const Locale('vi', 'VN');
        }
      }
      Get.updateLocale(locale.value);
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi tải ngôn ngữ: ${e.message}\n$stackTrace', isError: true);
      locale.value = const Locale('vi', 'VN');
    } catch (e, stackTrace) {
      Get.log('Lỗi không xác định khi tải ngôn ngữ: $e\n$stackTrace', isError: true);
      locale.value = const Locale('vi', 'VN');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    isLoading.value = true;
    try {
      locale.value = newLocale;
      await Get.updateLocale(newLocale);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageCodeKey, newLocale.languageCode);
      await prefs.setString(_countryCodeKey, newLocale.countryCode ?? '');
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi đổi ngôn ngữ: ${e.message}\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_language_change'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khi đổi ngôn ngữ: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_language_change'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
