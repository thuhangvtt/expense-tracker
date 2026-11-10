import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:expense_tracker/widgets/app_theme.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../auth/domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../core/models/category.dart';
import '../../../core/models/transaction.dart';
import '../domain/transaction_controller.dart';
import 'transaction_detail_screen.dart';

class HistoryTransactionScreen extends StatefulWidget {
  const HistoryTransactionScreen({super.key});

  @override
  State<HistoryTransactionScreen> createState() =>
      _HistoryTransactionScreenState();
}

class _HistoryTransactionScreenState extends State<HistoryTransactionScreen>
    with SingleTickerProviderStateMixin {
  final TransactionController _transactionController = Get.find<TransactionController>();
  final ScrollController _scrollController = ScrollController();
  final AuthController _authController = Get.find<AuthController>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _transactionController.refreshTransactions();
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _transactionController.getTransactions();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openFilterSheet(
      List<CategoryModel> categories, double maxAmountInData) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.transparent,
      builder: (ctx) => _FilterBottomSheet(
        categories: categories,
        maxAmountInData: maxAmountInData,
        initialPeriod: _transactionController.historyFilterPeriod.value,
        initialCategoryId: _transactionController.historyFilterCategoryId.value,
        initialCustomFrom: _transactionController.historyFilterCustomFrom.value,
        initialCustomTo: _transactionController.historyFilterCustomTo.value,
        initialMinAmount: _transactionController.historyFilterMinAmount.value,
        initialMaxAmount: _transactionController.historyFilterMaxAmount.value,
        onApply: (period, categoryId, from, to, minAmt, maxAmt) {
          _transactionController.setHistoryFilters(
            period: period,
            categoryId: categoryId,
            from: from,
            to: to,
            minAmt: minAmt,
            maxAmt: maxAmt,
          );
        },
        onReset: () {
          _transactionController.resetHistoryFilters();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _authController.currentUid;
    final currency = _authController.currentUser.value?.selectedCurrency ?? 'VND';
    final colors = context.colors;

    if (uid == null) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(child: Text('not_logged_in'.tr)),
      );
    }

    return Obx(() {
      if (_transactionController.isLoading.value && _transactionController.transactions.isEmpty) {
        return Scaffold(
          backgroundColor: colors.background,
          body: const Center(
              child: CircularProgressIndicator(color: AppColor.primaryLight)),
        );
      }

      final categoryMap = <String, CategoryModel>{};
      for (final t in _transactionController.transactions) {
        categoryMap[t.category.id] = t.category;
      }
      final categories = categoryMap.values.toList();

      double maxAmountInData = _transactionController.transactions.isEmpty
          ? 10000000
          : _transactionController.transactions
              .map((t) => t.baseAmount)
              .reduce((a, b) => a > b ? a : b);

      final filtered = _transactionController.filteredHistoryTransactions;
      
      double totalIncome = 0, totalExpense = 0;
      for (final t in filtered) {
        if (t.type == TransactionType.income) totalIncome += t.baseAmount;
        if (t.type == TransactionType.expense) totalExpense += t.baseAmount;
      }

      return Scaffold(
        backgroundColor: colors.background,
        appBar: _buildAppBar(categories, maxAmountInData),
        body: Column(
          children: [
            if (_transactionController.historyHasActiveFilter.value) _buildFilterBadge(),
            _buildSummaryStrip(totalIncome, totalExpense, currency),
            if (categories.isNotEmpty) _buildCategoryChips(categories),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _transactionController.refreshTransactions(),
                color: AppColor.primaryLight,
                backgroundColor: colors.card,
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          _buildEmptyState(),
                        ],
                      )
                    : _buildTransactionList(filtered, currency),
              ),
            ),
          ],
        ),
      );
    });
  }

  PreferredSizeWidget _buildAppBar(
      List<CategoryModel> categories, double maxAmountInData) {
    return AppBar(
      backgroundColor: AppColor.primaryLight,
      elevation: 0,
      surfaceTintColor: AppColor.transparent,
      centerTitle: true,
      foregroundColor: AppColor.white,
      title: Text('transaction_history'.tr,
          style: AppTypography.subtitleBoldOnColor),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColor.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 16, color: AppColor.white),
        ),
        onPressed: () => Get.back(),
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _transactionController.historyHasActiveFilter.value
                      ? AppColor.white.withValues(alpha: 0.35)
                      : AppColor.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: AppColor.white,
                ),
              ),
              onPressed: () => _openFilterSheet(categories, maxAmountInData),
            ),
            if (_transactionController.historyHasActiveFilter.value)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColor.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildFilterBadge() {
    final period = _transactionController.historyFilterPeriod.value;
    final customFrom = _transactionController.historyFilterCustomFrom.value;
    final customTo =_transactionController.historyFilterCustomTo.value;
    final categoryId = _transactionController.historyFilterCategoryId.value;
    final minAmount = _transactionController.historyFilterMinAmount.value;
    final maxAmount = _transactionController.historyFilterMaxAmount.value;

    final parts = <String>[];
    if (period == 'day') parts.add('today'.tr);
    if (period == 'week') parts.add('1_week_label'.tr);
    if (period == 'month') parts.add('1_month_label'.tr);
    if (period == 'custom' &&
        customFrom != null &&
        customTo != null) {
      parts.add(
          '${DateFormat('dd/MM').format(customFrom)} – ${DateFormat('dd/MM').format(customTo)}');
    }
    if (categoryId != null) parts.add('1_category'.tr);
    if (minAmount > 0 || maxAmount < 999999999) {
      parts.add('amount'.tr);
    }

    return Container(
      color: AppColor.primaryLight.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.filter_alt_rounded,
              size: 14, color: AppColor.primaryLight),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${'filtering'.tr}: ${parts.join(' · ')}',
              style: AppTypography.captionBoldPrimary,
            ),
          ),
          GestureDetector(
            onTap: () {
              _transactionController.resetHistoryFilters();
            },
            child: const Icon(Icons.close_rounded,
              size: 16, color: AppColor.primaryLight),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip(
      double income, double expense, String currency) {
    final formatter = NumberFormat('#,###');
    final colors = context.colors;
    return Container(
      color: colors.background,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: _SummaryChip(
              label: 'income'.tr,
              amount: formatter.format(income),
              currency: currency,
              color: AppColor.primaryLight,
              bgColor: colors.primarySurface,
              icon: Icons.arrow_downward_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryChip(
              label: 'expense'.tr,
              amount: formatter.format(expense),
              currency: currency,
              color: AppColor.error,
              bgColor: colors.errorSurface,
              icon: Icons.arrow_upward_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(List<CategoryModel> categories) {
    final colors = context.colors;
    return Container(
      color: colors.background,
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _CategoryChip(
              label: 'all'.tr,
              icon: Icons.apps_rounded,
              color: AppColor.primaryLight,
              isSelected: _transactionController.historyFilterCategoryId.value == null,
              onTap: () => _transactionController.setHistoryCategory(null),
            ),
            const SizedBox(width: 8),
            ...categories.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _CategoryChip(
                    label: cat.localizedName,
                    icon: cat.icon,
                    color: cat.color,
                    isSelected: _transactionController.historyFilterCategoryId.value == cat.id,
                    onTap: () => _transactionController.setHistoryCategory(
                        _transactionController.historyFilterCategoryId.value == cat.id ? null : cat.id),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(
      List<TransactionModel> transactions, String currency) {
    final grouped = <String, List<TransactionModel>>{};
    for (final t in transactions) {
      final key = DateFormat('dd/MM/yyyy').format(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: grouped.length + (_transactionController.hasMore.value ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == grouped.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
                child: CircularProgressIndicator(color: AppColor.primaryLight)),
          );
        }
        final dateKey = grouped.keys.elementAt(i);
        final group = grouped[dateKey]!;
        return _DateGroup(
            dateKey: dateKey, transactions: group, currency: currency);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColor.primaryLight.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long_rounded,
                size: 56, color: AppColor.primaryLight),
          ),
          const SizedBox(height: 20),
          Text('no_transactions_found'.tr,
              style: AppTypography.subtitleBold),
          const SizedBox(height: 8),
          Text('empty_history_hint'.tr,
              style: AppTypography.bodySmallSub,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  final List<CategoryModel> categories;
  final double maxAmountInData;
  final String initialPeriod;
  final String? initialCategoryId;
  final DateTime? initialCustomFrom;
  final DateTime? initialCustomTo;
  final double initialMinAmount;
  final double initialMaxAmount;
  final Function(String period, String? categoryId, DateTime? from,
      DateTime? to, double minAmt, double maxAmt) onApply;
  final VoidCallback onReset;

  const _FilterBottomSheet({
    required this.categories,
    required this.maxAmountInData,
    required this.initialPeriod,
    required this.initialCategoryId,
    required this.initialCustomFrom,
    required this.initialCustomTo,
    required this.initialMinAmount,
    required this.initialMaxAmount,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late String _period;
  String? _categoryId;
  DateTime? _customFrom;
  DateTime? _customTo;
  late RangeValues _amountRange;
  late double _maxAmount;

  static const _periods = [
    {'id': 'all', 'label': 'Tất cả', 'icon': Icons.all_inclusive_rounded},
    {'id': 'day', 'label': 'Hôm nay', 'icon': Icons.today_rounded},
    {'id': 'week', 'label': '7 ngày', 'icon': Icons.date_range_rounded},
    {'id': 'month', 'label': 'Tháng này', 'icon': Icons.calendar_month_rounded},
    {'id': 'custom', 'label': 'Tùy chọn', 'icon': Icons.tune_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _period = widget.initialPeriod;
    _categoryId = widget.initialCategoryId;
    _customFrom = widget.initialCustomFrom;
    _customTo = widget.initialCustomTo;
    _maxAmount = widget.maxAmountInData <= 0 ? 10000000 : widget.maxAmountInData;
    final clampedMax = widget.initialMaxAmount > _maxAmount
        ? _maxAmount
        : widget.initialMaxAmount;
    _amountRange = RangeValues(widget.initialMinAmount, clampedMax);
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom
          ? (_customFrom ?? DateTime.now())
          : (_customTo ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColor.primaryLight,
            onPrimary: AppColor.textOnColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _customFrom = picked;
          if (_customTo != null && _customTo!.isBefore(picked)) {
            _customTo = picked;
          }
        } else {
          _customTo = picked;
        }
      });
    }
  }

  String _formatAmount(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}tỷ';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)}tr';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Text(
                    'filter_title'.tr,
                    style: AppTypography.titleBold,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      widget.onReset();
                      Navigator.of(context).pop();
                    },
                    child: Text('reset_filter'.tr,
                        style: AppTypography.bodySmallError),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // THỜI GIAN
                  _SectionLabel(
                      icon: Icons.calendar_today_rounded,
                      label: 'filter_by_period'.tr),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _periods.map((p) {
                      final id = p['id'] as String;
                      final isSelected = _period == id;
                      final labelText = id == 'all'
                          ? 'all'.tr
                          : id == 'day'
                              ? 'today'.tr
                              : id == 'week'
                                  ? '1_week_label'.tr
                                  : id == 'month'
                                      ? '1_month_label'.tr
                                      : 'custom_time'.tr;
                      return GestureDetector(
                        onTap: () => setState(() => _period = id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColor.primaryLight
                                : colors.elevated,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColor.primaryLight
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    )
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(p['icon'] as IconData,
                                  size: 15,
                                  color: isSelected
                                      ? AppColor.white
                                      : colors.textSecondary),
                              const SizedBox(width: 6),
                              Text(
                                labelText,
                                style: isSelected
                                    ? AppTypography.bodySmallBoldOnColor
                                    : AppTypography.bodySmallBold,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Custom date range picker
                  if (_period == 'custom') ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColor.primaryLight.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _DatePickerBox(
                              label: 'from_date'.tr,
                              date: _customFrom,
                              onTap: () => _pickDate(true),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(Icons.arrow_forward_rounded,
                                color: colors.textSecondary,
                                size: 20),
                          ),
                          Expanded(
                            child: _DatePickerBox(
                              label: 'to_date'.tr,
                              date: _customTo,
                              onTap: () => _pickDate(false),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── DANH MỤC ──
                  if (widget.categories.isNotEmpty) ...[
                    _SectionLabel(
                        icon: Icons.category_rounded,
                        label: 'filter_by_category'.tr),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _categoryId = null),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: _categoryId == null
                                  ? AppColor.primaryLight
                                  : colors.elevated,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: _categoryId == null
                                    ? AppColor.primaryLight
                                    : colors.border,
                              ),
                            ),
                            child: Text(
                              'all'.tr,
                              style: _categoryId == null
                                  ? AppTypography.bodySmallBoldOnColor
                                  : AppTypography.bodySmallBold,
                            ),
                          ),
                        ),
                        ...widget.categories.map((cat) {
                          final isSelected = _categoryId == cat.id;
                          return GestureDetector(
                            onTap: () => setState(() => _categoryId =
                                isSelected ? null : cat.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? cat.color
                                    : colors.elevated,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected
                                      ? cat.color
                                      : colors.border,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color:
                                              cat.color.withValues(alpha: 0.25),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        )
                                      ]
                                    : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(cat.icon,
                                      size: 14,
                                      color: isSelected
                                          ? AppColor.white
                                          : cat.color),
                                  const SizedBox(width: 6),
                                  Text(
                                    cat.localizedName,
                                    style: isSelected
                                        ? AppTypography.bodySmallBoldOnColor
                                        : AppTypography.bodySmallBold,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Mức tiền
                  _SectionLabel(
                      icon: Icons.attach_money_rounded,
                      label: 'filter_by_amount'.tr),
                  const SizedBox(height: 6),
                  // Tooltip labels
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _AmountTooltip(
                          value: _formatAmount(_amountRange.start),
                          label: 'from'.tr),
                      _AmountTooltip(
                          value: _formatAmount(_amountRange.end),
                          label: 'to'.tr),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColor.primaryLight,
                      inactiveTrackColor:
                          AppColor.primaryLight.withValues(alpha: 0.15),
                      thumbColor: AppColor.primaryLight,
                      overlayColor:
                          AppColor.primaryLight.withValues(alpha: 0.15),
                      rangeThumbShape: const RoundRangeSliderThumbShape(
                          enabledThumbRadius: 12),
                      trackHeight: 6,
                    ),
                    child: RangeSlider(
                      values: _amountRange,
                      min: 0,
                      max: _maxAmount,
                      divisions: 100,
                      onChanged: (v) => setState(() => _amountRange = v),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('0',
                          style: AppTypography.captionSub),
                      Text(_formatAmount(_maxAmount),
                          style: AppTypography.captionSub),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),

            // Apply button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_period == 'custom' &&
                        (_customFrom == null || _customTo == null)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('select_date_range_warning'.tr),
                          backgroundColor: AppColor.error,
                        ),
                      );
                      return;
                    }
                    widget.onApply(
                      _period,
                      _categoryId,
                      _customFrom,
                      _customTo,
                      _amountRange.start,
                      _amountRange.end,
                    );
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.search_rounded, size: 20),
                  label: Text(
                    'apply_filter'.tr,
                    style: AppTypography.button,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryLight,
                    foregroundColor: AppColor.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    shadowColor: AppColor.primaryLight.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionLabel(
      {required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColor.primaryLight.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: AppColor.primaryLight),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: AppTypography.bodyBold),
      ],
    );
  }
}

class _DatePickerBox extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _DatePickerBox(
      {required this.label,
      required this.date,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: date != null
                  ? AppColor.primaryLight
                  : colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppTypography.tiny),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 13,
                    color: date != null
                        ? AppColor.primaryLight
                        : colors.textHint),
                const SizedBox(width: 5),
                Text(
                  date != null
                      ? DateFormat('dd/MM/yyyy').format(date!)
                      : 'select_date'.tr,
                  style: AppTypography.bodySmallBold,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountTooltip extends StatelessWidget {
  final String value;
  final String label;
  const _AmountTooltip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColor.primaryLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label,
              style: AppTypography.tinyPrimary),
          Text(value,
              style: AppTypography.bodySmallBoldPrimary),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label, amount, currency;
  final Color color, bgColor;
  final IconData icon;

  const _SummaryChip({
    required this.label,
    required this.amount,
    required this.currency,
    required this.color,
    required this.bgColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isExpense = color == AppColor.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: isExpense
                        ? AppTypography.captionError
                        : AppTypography.captionPrimary),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('$amount $currency',
                      style: isExpense
                          ? AppTypography.bodySmallBoldError
                          : AppTypography.bodySmallBoldPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : colors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: isSelected
                  ? color
                  : colors.border,
              width: 1.5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ]
              : [
                  BoxShadow(
                      color: colors.shadow,
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? AppColor.white : color),
            const SizedBox(width: 6),
            Text(label,
                style: isSelected
                    ? AppTypography.bodySmallOnColor
                    : AppTypography.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DateGroup extends StatelessWidget {
  final String dateKey;
  final List<TransactionModel> transactions;
  final String currency;

  const _DateGroup(
      {required this.dateKey,
      required this.transactions,
      required this.currency});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final date = DateFormat('dd/MM/yyyy').parse(dateKey);
    final now = DateTime.now();
    String dayLabel;
    if (DateFormat('dd/MM/yyyy').format(now) == dateKey) {
      dayLabel = 'today'.tr;
    } else if (DateFormat('dd/MM/yyyy')
            .format(now.subtract(const Duration(days: 1))) ==
        dateKey) {
      dayLabel = 'yesterday'.tr;
    } else {
      dayLabel =
          DateFormat('EEEE, dd/MM/yyyy', Get.locale?.toString()).format(date);
    }

    final formatter = NumberFormat('#,###');
    double dayTotal = 0;
    for (final t in transactions) {
      if (t.type == TransactionType.income) dayTotal += t.baseAmount;
      if (t.type == TransactionType.expense) dayTotal -= t.baseAmount;
    }
    final isPositive = dayTotal >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dayLabel,
                style: AppTypography.bodySmallBold),
            Text(
              '${isPositive ? '+' : ''}${formatter.format(dayTotal)} $currency',
              style: isPositive ? AppTypography.bodySmallBoldPrimary : AppTypography.bodySmallBoldError,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: colors.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            children: transactions.asMap().entries.map((entry) {
              final idx = entry.key;
              final t = entry.value;
              return _TransactionTile(
                  transaction: t,
                  currency: currency,
                  isLast: idx == transactions.length - 1);
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final String currency;
  final bool isLast;

  const _TransactionTile(
      {required this.transaction,
      required this.currency,
      required this.isLast});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isIncome = transaction.type == TransactionType.income;
    final isExpense = transaction.type == TransactionType.expense;
    final amountColor = isIncome
        ? AppColor.primaryLight
        : isExpense
            ? AppColor.error
            : AppColor.info;
    final amountSign = isIncome ? '+' : isExpense ? '-' : '↔';
    final formatter = NumberFormat('#,###');
    final timeStr = DateFormat('HH:mm').format(transaction.date);

    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) =>
              TransactionDetailScreen(transaction: transaction))),
      borderRadius: isLast
          ? const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20))
          : BorderRadius.zero,
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: transaction.category.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(transaction.category.icon,
                      color: transaction.category.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(transaction.category.localizedName,
                          style: AppTypography.bodySmallBold),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: amountColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isIncome
                                  ? 'income'.tr
                                  : isExpense
                                      ? 'expense'.tr
                                      : 'transfer'.tr,
                              style: isIncome
                                  ? AppTypography.tinyBoldPrimary
                                  : (isExpense
                                      ? AppTypography.tinyBoldError
                                      : AppTypography.tinyBold),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(timeStr,
                              style: AppTypography.captionSub),
                        ],
                      ),
                      if (transaction.note.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(transaction.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.captionSub),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$amountSign${formatter.format(transaction.baseAmount)}',
                      style: isIncome
                          ? AppTypography.bodyBoldPrimary
                          : (isExpense
                              ? AppTypography.bodyBoldError
                              : AppTypography.bodyBold),
                    ),
                    Text(currency,
                        style: AppTypography.captionSub),
                    const SizedBox(height: 4),
                    Icon(Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.border),
                  ],
                ),
              ],
            ),
          ),
          if (!isLast)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                  height: 1,
                  color: colors.divider),
            ),
        ],
      ),
    );
  }
}