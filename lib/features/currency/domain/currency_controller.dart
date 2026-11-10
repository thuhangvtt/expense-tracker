import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/models/currency.dart';
import '../../../core/utils/error_handler.dart';
import '../../auth/domain/auth_controller.dart';
import '../data/repository/currency_repository.dart';

class CurrencyController extends GetxController {
  final ICurrencyRepository repository;

  CurrencyController({required this.repository});

  final RxList<Currency> currencies = <Currency>[].obs;
  final RxList<Currency> filteredCurrencies = <Currency>[].obs;
  final RxBool isLoading = false.obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCurrencies();
  }

  Future<void> loadCurrencies() async {
    isLoading.value = true;
    try {
      final list = await repository.getCurrencies();
      _parseAndSetCurrencies(list);
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException loadCurrencies: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_loading_currencies'.tr,
        stackTrace: stackTrace,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException loadCurrencies: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi loadCurrencies không xác định: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_loading_currencies'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _parseAndSetCurrencies(List<Currency> list) {
    try {
      list.sort((a, b) => a.name.compareTo(b.name));
      final priorityCodes = ['USD', 'GBP', 'EUR', 'VND', 'CNY'];
      final priorityList = <Currency>[];
      final otherList = <Currency>[];

      for (var code in priorityCodes) {
        final found = list.firstWhereOrNull((c) => c.code == code);
        if (found != null) {
          priorityList.add(found);
        }
      }
      for (var c in list) {
        if (!priorityCodes.contains(c.code)) {
          otherList.add(c);
        }
      }
      currencies.value = [...priorityList, ...otherList];
      filteredCurrencies.value = currencies;
    } catch (e, stackTrace) {
      Get.log('Lỗi _parseAndSetCurrencies: $e\n$stackTrace', isError: true);
    }
  }

  void filterCurrencies(String query) {
    try {
      searchQuery.value = query;
      if (query.trim().isEmpty) {
        filteredCurrencies.value = currencies;
      } else {
        final q = query.toLowerCase();
        filteredCurrencies.value = currencies.where((c) {
          return c.name.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              c.symbol.toLowerCase().contains(q);
        }).toList();
      }
    } catch (e, stackTrace) {
      Get.log('Lỗi filterCurrencies: $e\n$stackTrace', isError: true);
    }
  }

  Currency? get selectedCurrency {
    try {
      if (Get.isRegistered<AuthController>()) {
        final activeCode =
            Get.find<AuthController>().currentUser.value?.selectedCurrency ??
                'VND';
        return currencies.firstWhereOrNull((c) => c.code == activeCode);
      }
      return null;
    } catch (e, stackTrace) {
      Get.log('Lỗi selectedCurrency getter: $e\n$stackTrace', isError: true);
      return null;
    }
  }

  Future<void> selectCurrency(Currency currency) async {
    isLoading.value = true;
    try {
      if (Get.isRegistered<AuthController>()) {
        await Get.find<AuthController>().updateSelectedCurrency(currency.code);
      }
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException selectCurrency: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'currency_update_failed'.tr,
        stackTrace: stackTrace,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException selectCurrency: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi selectCurrency: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'currency_update_failed'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
