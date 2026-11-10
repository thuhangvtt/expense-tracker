import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/auth_controller.dart';
import '../../../core/models/spending_jar.dart';
import '../../../core/utils/error_handler.dart';
import '../data/repository/jar_repository.dart';

class JarController extends GetxController {
  final IJarRepository repository;

  JarController({required this.repository});

  final _uuid = const Uuid();

  var selectedJar = Rxn<SpendingJar>();
  RxList<SpendingJar> jars = <SpendingJar>[].obs;

  RxMap<String, double> spentMap = <String, double>{}.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadJars();
  }

  String? get _uid => Get.find<AuthController>().currentUid;

  // Tải danh sách hũ chi tiêu từ Firestore
  Future<void> loadJars() async {
    final uid = _uid;
    if (uid == null) return;
    isLoading.value = true;
    try {
      final list = await repository.getJars(uid);
      list.sort((a, b) => b.startDate.compareTo(a.startDate));
      jars.value = list;
      // Load spent amounts
      await _loadSpentAmounts();
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException loadJars: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_loading_jars'.tr,
        stackTrace: stackTrace,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException loadJars: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on TimeoutException catch (e, stackTrace) {
      Get.log('TimeoutException loadJars: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_timeout'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi loadJars không xác định: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_loading_jars'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Tính tổng số tiền đã tiêu cho mỗi hũ dựa trên transactions
  Future<void> _loadSpentAmounts() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final transactions = await repository.getExpenseTransactions(uid);

      final Map<String, double> newSpentMap = {};
      for (final jar in jars) {
        double total = 0.0;
        for (final tx in transactions) {
          if (tx.jarId == jar.id) {
            total += tx.baseAmount;
          }
        }
        newSpentMap[jar.id] = total;
      }
      spentMap.value = newSpentMap;
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException _loadSpentAmounts: ${e.code} - ${e.message}\n$stackTrace', isError: true);
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException _loadSpentAmounts: $e\n$stackTrace', isError: true);
    } catch (e, stackTrace) {
      Get.log('Lỗi _loadSpentAmounts: $e\n$stackTrace', isError: true);
    }
  }

  // Tạo hũ chi tiêu mới
  Future<bool> createJar({
    required String name,
    required double limitAmount,
    int durationDays = 30,
    String currencyCode = 'VND',
    int? iconCodePoint,
  }) async {
    final uid = _uid;
    if (uid == null) {
      Get.snackbar(
        'error'.tr,
        'user_not_logged_in'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    if (name.trim().isEmpty) {
      Get.snackbar(
        'error'.tr,
        'enter_jar_name_warning'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    if (limitAmount <= 0) {
      Get.snackbar(
        'error'.tr,
        'limit_greater_zero'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final jar = SpendingJar(
        id: _uuid.v4(),
        userId: uid,
        name: name.trim(),
        limitAmount: limitAmount,
        durationDays: durationDays,
        startDate: DateTime.now(),
        currencyCode: currencyCode,
        iconCodePoint: iconCodePoint,
      );

      await repository.createJar(jar);

      jars.insert(0, jar);
      spentMap[jar.id] = 0.0;
      return true;
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException createJar: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_creating_jar'.tr,
        stackTrace: stackTrace,
      );
      return false;
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException createJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } catch (e, stackTrace) {
      Get.log('Lỗi createJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_creating_jar'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Xóa hũ chi tiêu
  Future<void> deleteJar(String jarId) async {
    isLoading.value = true;
    try {
      await repository.deleteJar(jarId);
      jars.removeWhere((j) => j.id == jarId);
      spentMap.remove(jarId);
      Get.snackbar(
        'success'.tr,
        'jar_deleted_success'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException deleteJar: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_deleting_jar'.tr,
        stackTrace: stackTrace,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException deleteJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi deleteJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_deleting_jar'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Cập nhật hũ chi tiêu
  Future<bool> updateJar({
    required SpendingJar jar,
    required String name,
    required double limitAmount,
    required int durationDays,
    required int? iconCodePoint,
  }) async {
    if (name.trim().isEmpty) {
      Get.snackbar(
        'error'.tr,
        'enter_jar_name_warning'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }

    final spent = getSpent(jar.id);
    if (limitAmount < spent) {
      Get.snackbar(
        'error'.tr,
        'jar_limit_less_than_spent'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
    isLoading.value = true;
    try {
      final updatedJar = jar.copyWith(
        name: name.trim(),
        limitAmount: limitAmount,
        durationDays: durationDays,
        iconCodePoint: iconCodePoint,
      );

      await repository.updateJar(updatedJar);

      final index = jars.indexWhere((j) => j.id == jar.id);
      if (index != -1) {
        jars[index] = updatedJar;
      }
      return true;
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException updateJar: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_updating_jar'.tr,
        stackTrace: stackTrace,
      );
      return false;
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException updateJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } catch (e, stackTrace) {
      Get.log('Lỗi updateJar: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_updating_jar'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Lấy số tiền đã tiêu của một jar
  double getSpent(String jarId) => spentMap[jarId] ?? 0.0;

  // Lấy số tiền còn lại
  double getRemaining(String jarId, double limit) => limit - getSpent(jarId);
}
