import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/core/models/category.dart';
import 'package:expense_tracker/core/models/transaction.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../auth/domain/auth_controller.dart';
import '../../jar/domain/jar_controller.dart';
import '../../currency/data/service/exchange_rate_service.dart';
import '../../../core/utils/error_handler.dart';
import '../data/repository/transaction_repository.dart';

class TransactionController extends GetxController {
  final TransactionType initialType;
  final ITransactionRepository repository;

  TransactionController({
    required this.initialType,
    required this.repository,
  });
  final AuthController _authController = Get.find<AuthController>();

  RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final Rxn<DateTime> statsFromDate = Rxn<DateTime>();
  final Rxn<DateTime> statsToDate = Rxn<DateTime>();

  // History Screen Filters
  final RxString historyFilterPeriod = 'all'.obs;
  final Rxn<DateTime> historyFilterCustomFrom = Rxn<DateTime>();
  final Rxn<DateTime> historyFilterCustomTo = Rxn<DateTime>();
  final RxnString historyFilterCategoryId = RxnString();
  final RxDouble historyFilterMinAmount = 0.0.obs;
  final RxDouble historyFilterMaxAmount = 999999999.0.obs;
  final RxBool historyHasActiveFilter = false.obs;

  void setHistoryFilters({
    required String period,
    String? categoryId,
    DateTime? from,
    DateTime? to,
    required double minAmt,
    required double maxAmt,
  }) {
    historyFilterPeriod.value = period;
    historyFilterCategoryId.value = categoryId;
    historyFilterCustomFrom.value = from;
    historyFilterCustomTo.value = to;
    historyFilterMinAmount.value = minAmt;
    historyFilterMaxAmount.value = maxAmt;
    historyHasActiveFilter.value = period != 'all' ||
        categoryId != null ||
        minAmt > 0 ||
        maxAmt < 999999999;
  }

  void resetHistoryFilters() {
    historyFilterPeriod.value = 'all';
    historyFilterCategoryId.value = null;
    historyFilterCustomFrom.value = null;
    historyFilterCustomTo.value = null;
    historyFilterMinAmount.value = 0;
    historyFilterMaxAmount.value = 999999999;
    historyHasActiveFilter.value = false;
  }

  void setHistoryCategory(String? categoryId) {
    historyFilterCategoryId.value = categoryId;
    historyHasActiveFilter.value = historyFilterPeriod.value != 'all' ||
        categoryId != null ||
        historyFilterMinAmount.value > 0 ||
        historyFilterMaxAmount.value < 999999999;
  }

  List<TransactionModel> get filteredHistoryTransactions {
    final now = DateTime.now();
    DateTime? from;
    DateTime? to;

    if (historyFilterPeriod.value == 'day') {
      from = DateTime(now.year, now.month, now.day);
      to = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (historyFilterPeriod.value == 'week') {
      from = now.subtract(const Duration(days: 7));
      to = now;
    } else if (historyFilterPeriod.value == 'month') {
      from = DateTime(now.year, now.month, 1);
      to = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    } else if (historyFilterPeriod.value == 'custom') {
      from = historyFilterCustomFrom.value;
      final customTo = historyFilterCustomTo.value;
      to = customTo != null
          ? DateTime(customTo.year, customTo.month, customTo.day, 23, 59, 59)
          : null;
    }

    return transactions.where((t) {
      if (historyFilterCategoryId.value != null &&
          t.category.id != historyFilterCategoryId.value) {
        return false;
      }
      if (from != null && t.date.isBefore(from)) return false;
      if (to != null && t.date.isAfter(to)) return false;
      if (t.baseAmount < historyFilterMinAmount.value ||
          t.baseAmount > historyFilterMaxAmount.value) {
        return false;
      }
      return true;
    }).toList();
  }

  var selectedType = TransactionType.expense.obs;
  final RxDouble amount = 0.0.obs;
  final RxString selectedCurrencyCode = 'USD'.obs;
  var selectedCategory = Rxn<CategoryModel>();
  var note = ''.obs;
  var selectedDate = DateTime.now().obs;
  var selectedJarId = Rxn<String>();
  final RxString amountError = ''.obs;
  final RxString categoryError = ''.obs;

  final RxBool isLoading = false.obs;
  final _uuid = const Uuid();
  DocumentSnapshot? _lastDoc;
  final int _limit = 10;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    try {
      selectedType.value = initialType;
      loadDefaultCurrency();

      debounce(
        selectedPeriod,
        (_) => loadDashboardData(),
        time: const Duration(milliseconds: 500),
      );
      debounce(
        selectedDashboardType,
        (_) => loadDashboardData(),
        time: const Duration(milliseconds: 500),
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khởi tạo TransactionController: $e\n$stackTrace', isError: true);
    }
  }

  void loadDefaultCurrency() {
    try {
      final userCurrency = _authController.currentUser.value?.selectedCurrency;
      if (userCurrency != null && userCurrency.isNotEmpty) {
        selectedCurrencyCode.value = userCurrency;
      }
    } catch (e, stackTrace) {
      Get.log('Lỗi loadDefaultCurrency: $e\n$stackTrace', isError: true);
    }
  }

  Future<void> refreshTransactions() async {
    hasMore.value = true;
    _lastDoc = null;
    isLoading.value = true;
    transactions.clear();
    await getTransactions();
  }

  Future<void> getTransactions() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final uid = _authController.currentUid;
      if (uid == null) return;

      final result = await repository.getTransactions(
        uid: uid,
        limit: _limit,
        startAfter: _lastDoc,
      );

      if (result.transactions.length < _limit) {
        hasMore.value = false;
      }

      if (result.transactions.isNotEmpty) {
        _lastDoc = result.lastDoc;
        transactions.addAll(result.transactions);
      }
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException getTransactions: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(e, defaultMessage: 'error_loading_transactions'.tr, stackTrace: stackTrace);
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException getTransactions: $e\n$stackTrace', isError: true);
      Get.snackbar('error'.tr, 'error_network'.tr, snackPosition: SnackPosition.TOP);
    } on TimeoutException catch (e, stackTrace) {
      Get.log('TimeoutException getTransactions: $e\n$stackTrace', isError: true);
      Get.snackbar('error'.tr, 'error_timeout'.tr, snackPosition: SnackPosition.TOP);
    } catch (e, stackTrace) {
      Get.log('Lỗi getTransactions: $e\n$stackTrace', isError: true);
      Get.snackbar('error'.tr, 'error_loading_transactions'.tr, snackPosition: SnackPosition.TOP);
    } finally {
      isLoadingMore.value = false;
      isLoading.value = false;
    }
  }

  void setType(TransactionType type) => selectedType.value = type;

  void setAmount(double value) {
    amount.value = value;
    if (value > 0) amountError.value = '';
  }

  void setCurrency(String currencyCode) => selectedCurrencyCode.value = currencyCode;

  void setCategory(CategoryModel category) {
    selectedCategory.value = category;
    categoryError.value = '';
  }

  void setNote(String value) => note.value = value;

  void setDate(DateTime date) => selectedDate.value = date;

  void setJar(String? jarId) {
    selectedJarId.value = jarId;
    amountError.value = '';
  }

  Future<bool> saveTransaction() async {
    bool hasValidationError = false;
    if (amount.value <= 0) {
      amountError.value = 'enter_amount_warning'.tr;
      hasValidationError = true;
    }
    if (selectedCategory.value == null) {
      categoryError.value = 'select_category_warning'.tr;
      hasValidationError = true;
    }
    if (hasValidationError) return false;

    isLoading.value = true;
    try {
      final auth = Get.find<AuthController>();
      final userId = auth.currentUid;
      final baseCurrency = auth.currentUser.value?.selectedCurrency ?? 'VND';

      if (userId == null) {
        Get.snackbar('error'.tr, 'user_not_logged_in'.tr, snackPosition: SnackPosition.TOP);
        return false;
      }

      // Quy đổi số tiền sang tiền tệ gốc của user
      final baseAmount = await ExchangeRateService().convert(
        amount.value,
        selectedCurrencyCode.value,
        baseCurrency,
      );

      if (selectedType.value == TransactionType.expense && selectedJarId.value != null) {
        if (Get.isRegistered<JarController>()) {
          final jarCtrl = Get.find<JarController>();
          final jar = jarCtrl.jars.firstWhereOrNull((j) => j.id == selectedJarId.value);
          if (jar != null) {
            final remaining = jarCtrl.getRemaining(jar.id, jar.limitAmount);
            if (baseAmount > remaining) {
              amountError.value = 'jar_limit_exceeded'.tr;
              return false;
            }
          }
        }
      }

      final transaction = TransactionModel(
        id: _uuid.v4(),
        userId: userId,
        amount: amount.value,
        currencyCode: selectedCurrencyCode.value,
        baseAmount: baseAmount,
        baseCurrency: baseCurrency,
        type: selectedType.value,
        category: selectedCategory.value!,
        note: note.value,
        date: selectedDate.value,
        jarId: selectedJarId.value,
      );

      await repository.saveTransaction(transaction);

      if (selectedType.value == TransactionType.expense && selectedJarId.value != null) {
        if (Get.isRegistered<JarController>()) {
          final jarCtrl = Get.find<JarController>();
          final jarId = selectedJarId.value!;
          jarCtrl.spentMap[jarId] = (jarCtrl.spentMap[jarId] ?? 0.0) + baseAmount;
        }
      }

      transactions.insert(0, transaction);
      return true;
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException saveTransaction: ${e.code} - ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(e, defaultMessage: 'error_saving_transaction'.tr, stackTrace: stackTrace);
      return false;
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException saveTransaction: $e\n$stackTrace', isError: true);
      Get.snackbar('error'.tr, 'error_network'.tr, snackPosition: SnackPosition.TOP);
      return false;
    } catch (e, stackTrace) {
      Get.log('Lỗi saveTransaction: $e\n$stackTrace', isError: true);
      Get.snackbar('error'.tr, 'error_saving_transaction'.tr, snackPosition: SnackPosition.TOP);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  final RxString selectedPeriod = '1_month'.obs;
  var selectedDashboardType = TransactionType.expense.obs;

  RxList<TransactionModel> dashboardTransactions = <TransactionModel>[].obs;
  final RxBool isDashboardLoading = false.obs;

  void setPeriod(String period) => selectedPeriod.value = period;

  void setDashboardType(TransactionType type) => selectedDashboardType.value = type;

  //Lấy transactions theo period
  Future<void> loadDashboardData() async {
    final period = selectedPeriod.value;
    final type = selectedDashboardType.value;
    final now = DateTime.now();

    DateTime startDate;
    switch (period) {
      case '1_day':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case '1_week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case '1_month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case '6_months':
        startDate = DateTime(now.year, now.month - 6, 1);
        break;
      default:
        startDate = DateTime(now.year, now.month, 1);
    }

    isDashboardLoading.value = true;
    try {
      final uid = Get.find<AuthController>().currentUid;
      if (uid == null) return;

      dashboardTransactions.value = await repository.getDashboardTransactions(
        uid: uid,
        startDate: startDate,
        type: type,
      );

      Get.log('Đã tải ${dashboardTransactions.length} giao dịch cho khoảng thời gian=$period type=$type');
    } on FirebaseException catch (e, stackTrace) {
      Get.log('FirebaseException loadDashboardData: ${e.code} - ${e.message}\n$stackTrace', isError: true);
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException loadDashboardData: $e\n$stackTrace', isError: true);
    } catch (e, stackTrace) {
      Get.log('Lỗi khi tải dữ liệu dashboard: $e\n$stackTrace', isError: true);
    } finally {
      isDashboardLoading.value = false;
    }
  }

  // Hàm tính tiền theo category
  Map<String, double> calculateByCategory(List<TransactionModel> txList) {
    Map<String, double> categoryAmount = {};
    for (var tx in txList) {
      String categoryName = tx.category.name;
      categoryAmount[categoryName] = (categoryAmount[categoryName] ?? 0.0) + tx.baseAmount;
    }
    return categoryAmount;
  }
}
