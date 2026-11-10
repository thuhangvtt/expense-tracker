import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/firebase_constants.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/category.dart';
import '../../auth/domain/auth_controller.dart';
import '../../translation/domain/translation_controller.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final RxString name = 'Người dùng'.obs;
  final Rx<Locale> selectedLocale = const Locale('vi', 'VN').obs;
  final RxBool isLoading = false.obs;

  final RxDouble totalIncome = 0.0.obs;
  final RxDouble totalExpense = 0.0.obs;
  StreamSubscription<QuerySnapshot>? _txSub;

  @override
  void onInit() {
    super.onInit();
    try {
      if (Get.isRegistered<TranslationController>()) {
        final transCtrl = Get.find<TranslationController>();
        selectedLocale.value = transCtrl.locale.value;
        ever(transCtrl.locale, (loc) => selectedLocale.value = loc);
      } else {
        selectedLocale.value = Get.locale ?? const Locale('vi', 'VN');
      }

      if (Get.isRegistered<AuthController>()) {
        final auth = Get.find<AuthController>();
        if (auth.currentUser.value != null) {
          name.value = auth.currentUser.value!.name;
        }

        ever(auth.currentUser, (user) {
          if (user != null) {
            name.value = user.name;
            _listenToTransactions(auth.currentUid);
          } else {
            _txSub?.cancel();
            totalIncome.value = 0;
            totalExpense.value = 0;
          }
        });

        if (auth.currentUid != null) {
          _listenToTransactions(auth.currentUid);
        }
      }
    } catch (e, stackTrace) {
      Get.log('Lỗi khi khởi tạo HomeController: $e\n$stackTrace', isError: true);
    }
  }

  void _listenToTransactions(String? uid) {
    if (uid == null) return;
    _txSub?.cancel();
    _txSub = FirebaseFirestore.instance
        .collection(FirebaseConstants.transactionsCollection)
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      double inc = 0;
      double exp = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final tx = TransactionModel.fromMap(data);
        if (tx.type == TransactionType.income) {
          inc += tx.baseAmount;
        } else if (tx.type == TransactionType.expense) {
          exp += tx.baseAmount;
        }
      }
      totalIncome.value = inc;
      totalExpense.value = exp;
    }, onError: (e) {
      Get.log('Error listening to transactions: $e');
    });
  }

  void changeTab(int index) {
    try {
      currentIndex.value = index;
    } catch (e, stackTrace) {
      Get.log('Lỗi khi chuyển tab: $e\n$stackTrace', isError: true);
    }
  }

  Future<void> changeLanguage(Locale locale) async {
    isLoading.value = true;
    try {
      selectedLocale.value = locale;
      if (Get.isRegistered<TranslationController>()) {
        await Get.find<TranslationController>().setLocale(locale);
      } else {
        Get.updateLocale(locale);
      }
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException khi đổi ngôn ngữ trong HomeController: ${e.message}\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_language_change'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khi đổi ngôn ngữ: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_language_change'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _txSub?.cancel();
    super.onClose();
  }
}