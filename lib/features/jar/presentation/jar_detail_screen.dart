import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../domain/jar_controller.dart';
import '../data/repository/jar_repository_impl.dart';
import '../../auth/domain/auth_controller.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_theme.dart';
import '../../../widgets/app_typography.dart';
import '../../../core/models/spending_jar.dart';
import 'package:intl/intl.dart';

class JarDetailScreen extends StatefulWidget {
  const JarDetailScreen({super.key});

  @override
  State<JarDetailScreen> createState() => _JarDetailScreenState();
}

class _JarDetailScreenState extends State<JarDetailScreen>
    with TickerProviderStateMixin {
  late final JarController _jarController;
  late final AnimationController _fabAnimController;

  final Map<String, bool> _expandedMap = {};

  // Danh sach icon
  static const List<_JarIconOption> _iconOptions = [
    _JarIconOption(Icons.savings_rounded,        'Tiet kiem'),
    _JarIconOption(Icons.shopping_bag_rounded,   'Mua sam'),
    _JarIconOption(Icons.restaurant_rounded,     'An uong'),
    _JarIconOption(Icons.directions_car_rounded, 'Di chuyen'),
    _JarIconOption(Icons.home_rounded,           'Nha o'),
    _JarIconOption(Icons.flight_rounded,         'Du lich'),
    _JarIconOption(Icons.local_hospital_rounded, 'Y te'),
    _JarIconOption(Icons.menu_book_rounded,      'Giao duc'),
    _JarIconOption(Icons.sports_esports_rounded, 'Giai tri'),
    _JarIconOption(Icons.checkroom_rounded,      'Thoi trang'),
    _JarIconOption(Icons.pets_rounded,           'Thu cung'),
    _JarIconOption(Icons.sports_soccer_rounded,  'The thao'),
  ];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<JarController>()) {
      Get.put(JarController(repository: JarRepositoryImpl()));
    }
    _jarController = Get.find<JarController>();

    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimController.forward();
  }

  @override
  void dispose() {
    _fabAnimController.dispose();
    super.dispose();
  }

  String _formatMoney(double amount, String currency) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(amount)} $currency';
  }

  // Lay IconData tu iconCodePoint luu trong model
  IconData _iconFromCodePoint(int? codePoint) {
    if (codePoint == null) return Icons.savings_rounded;
    // ignore: non_const_argument_for_const_parameter
    return IconData(codePoint, fontFamily: 'MaterialIcons');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _jarController.loadJars,
        color: AppColor.primaryLight,
        backgroundColor: colors.card,
        child: Obx(() => _buildBody()),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColor.primaryLight,
      foregroundColor: AppColor.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Get.back(),
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
      ),
      title: Text(
        'jars_title'.tr,
        style: AppTypography.titleOnColor,
      ),
      actions: [
        Obx(() => _jarController.isLoading.value
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppColor.white,
                    strokeWidth: 2,
                  ),
                ),
              )
            : const SizedBox()),
      ],
    );
  }

  Widget _buildBody() {
    if (_jarController.isLoading.value && _jarController.jars.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.primaryLight),
      );
    }
    if (_jarController.jars.isEmpty) {
      return _buildEmptyState();
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _jarController.jars.length,
      itemBuilder: (context, index) {
        return _buildJarCard(_jarController.jars[index], index);
      },
    );
  }
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColor.primaryLight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.savings_rounded,
              size: 52,
              color: AppColor.primaryLight,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'empty_jars_desc'.tr,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
        ],
      ),
    );
  }

  Widget _buildJarCard(SpendingJar jar, int index) {
    final isExpanded = _expandedMap[jar.id] ?? false;
    final spent      = _jarController.getSpent(jar.id);
    final remaining  = _jarController.getRemaining(jar.id, jar.limitAmount);
    final progress   = jar.limitAmount > 0
        ? (spent / jar.limitAmount).clamp(0.0, 1.0)
        : 0.0;
    final isOverBudget = spent > jar.limitAmount;

    final cardGradients = [
      [ AppColor.primaryLight, AppColor.primaryDark.withValues(alpha: 0.8)],
    ];
    final gradient = cardGradients[index % cardGradients.length];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColor.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() {
            _expandedMap[jar.id] = !isExpanded;
          }),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _buildCardHeader(
                    jar, isExpanded, spent, progress, isOverBudget, gradient),
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild:
                      _buildCardDetails(jar, spent, remaining, isOverBudget),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(
    SpendingJar jar,
    bool isExpanded,
    double spent,
    double progress,
    bool isOverBudget,
    List<Color> gradient,
  ) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColor.borderDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _iconFromCodePoint(jar.iconCodePoint),
                  color: AppColor.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jar.name,
                      style: AppTypography.buttonBoldOnColor,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${jar.durationDays} ${'days'.tr} • ${'remaining'.tr.toLowerCase()} ${jar.remainingDays} ${'days'.tr}',
                      style: AppTypography.captionSubOnColor,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showJarFormBottomSheet(jar: jar),
                icon: Icon(
                  Icons.edit_rounded,
                  color: AppColor.white.withValues(alpha: 0.7),
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                onPressed: () => _confirmDelete(jar),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColor.white.withValues(alpha: 0.7),
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColor.white.withValues(alpha: 0.9),
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColor.white.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverBudget ? AppColor.error : AppColor.white,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'spent'.tr}: ${_formatMoney(spent, jar.currencyCode)}',
                style: AppTypography.captionOnColor,
              ),
              Text(
                '${'jar_target_amount'.tr}: ${_formatMoney(jar.limitAmount, jar.currencyCode)}',
                style: AppTypography.captionOnColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardDetails(
    SpendingJar jar,
    double spent,
    double remaining,
    bool isOverBudget,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.dividerDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _detailRow(Icons.account_balance_wallet_rounded, 'limit_amount'.tr,
              _formatMoney(jar.limitAmount, jar.currencyCode)),
          const Divider(color: AppColor.borderDark, height: 20),
          _detailRow(Icons.today_rounded, 'daily_limit'.tr,
              _formatMoney(jar.dailyLimit, jar.currencyCode)),
          const Divider(color: AppColor.borderDark, height: 20),
          _detailRow(
            Icons.shopping_cart_outlined,
            'spent'.tr,
            _formatMoney(spent, jar.currencyCode),
            valueColor: spent > 0
                ? (isOverBudget ? AppColor.error : AppColor.white)
                : AppColor.white.withValues(alpha: 0.6),
          ),
          const Divider(color: AppColor.borderDark, height: 20),
          _detailRow(
            isOverBudget
                ? Icons.warning_amber_rounded
                : Icons.account_balance_rounded,
            'remaining'.tr,
            isOverBudget
                ? '−${_formatMoney(remaining.abs(), jar.currencyCode)}'
                : _formatMoney(remaining, jar.currencyCode),
            valueColor: isOverBudget
                ? AppColor.error
                : AppColor.success,
          ),
          const Divider(color: AppColor.borderDark, height: 20),
          _detailRow(Icons.date_range_rounded, 'number_of_days'.tr,
              '${jar.durationDays}'),
          const Divider(color: AppColor.borderDark, height: 20),
          _detailRow(Icons.hourglass_bottom_rounded, 'remaining_days'.tr,
              '${jar.remainingDays}'),
          if (isOverBudget) ...[
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color:
                    AppColor.error.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColor.error.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppColor.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'overbudget_warning'.tr,
                      style: AppTypography.captionBoldError,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, color: AppColor.white.withValues(alpha: 0.8), size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: AppTypography.captionOnColor),
        ),
        Text(value,
            style: AppTypography.bodySmallBoldOnColor),
      ],
    );
  }

  Widget _buildFAB() {
    return ScaleTransition(
      scale: CurvedAnimation(
          parent: _fabAnimController, curve: Curves.elasticOut),
      child: FloatingActionButton.extended(
        onPressed: () => _showJarFormBottomSheet(),
        backgroundColor: AppColor.primaryLight,
        foregroundColor: AppColor.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('create_new_jar'.tr,
            style: AppTypography.bodySmallBold),
        elevation: 6,
      ),
    );
  }

  void _confirmDelete(SpendingJar jar) {
    if (_jarController.getSpent(jar.id) > 0) {
      Get.snackbar(
        'cannot_delete'.tr,
        '${'expense_jars'.tr} "${jar.name}" ${'jar_has_transactions'.tr}',
        backgroundColor: AppColor.error,
        colorText: AppColor.white,
      );
      return;
    }

    Get.dialog(AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('delete_jar'.tr),
      content: Text('delete_jar_confirm'.tr),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            _jarController.deleteJar(jar.id);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.error,
            foregroundColor: AppColor.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('delete'.tr),
        ),
      ],
    ));
  }

  void _showJarFormBottomSheet({SpendingJar? jar}) {
    final isEdit = jar != null;
    final nameController  = TextEditingController(text: jar?.name);
    // Format the number to remove decimals if they are zero for better UX
    final limitText = jar != null 
        ? (jar.limitAmount % 1 == 0 ? jar.limitAmount.toInt().toString() : jar.limitAmount.toString())
        : '';
    final limitController = TextEditingController(text: limitText);
    final daysController  = TextEditingController(text: jar?.durationDays.toString() ?? '30');
    final formKey         = GlobalKey<FormState>();

    // Mac dinh icon
    int selectedIconCodePoint = jar?.iconCodePoint ?? _iconOptions.first.icon.codePoint;
    bool isSubmitting = false;

    final auth         = Get.find<AuthController>();
    final userCurrency = auth.currentUser.value?.selectedCurrency ?? 'VND';
    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          final colors = context.colors;
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              left: 20,
              right: 20,
              top: 8,
            ),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: colors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(isEdit ? 'edit_jar'.tr : 'create_jar'.tr,
                        style: AppTypography.subtitleBold),
                    const SizedBox(height: 20),

                    Text(
                      'select_icon'.tr,
                      style: AppTypography.bodySmallBold,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 56,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _iconOptions.length,
                        itemBuilder: (_, i) {
                          final opt = _iconOptions[i];
                          final isSelected =
                              selectedIconCodePoint == opt.icon.codePoint;
                          return Tooltip(
                            message: opt.label,
                            child: GestureDetector(
                              onTap: () => setSheetState(() =>
                                  selectedIconCodePoint = opt.icon.codePoint),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.only(right: 8),
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.primaryLight
                                          .withValues(alpha: 0.15)
                                      : colors.elevated,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColor.primaryLight
                                        : colors.border,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  opt.icon,
                                  size: 26,
                                  color: isSelected
                                      ? AppColor.primaryLight
                                      : colors.iconSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Ten hu
                    TextFormField(
                      controller: nameController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: _inputDeco(
                        context: context,
                        label: 'jar_name'.tr,
                        hint: 'enter_jar_name'.tr,
                        icon: Icons.label_rounded,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'enter_jar_name_warning'.tr
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Han muc
                    TextFormField(
                      controller: limitController,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: _inputDeco(
                        context: context,
                        label: '${'limit_amount'.tr} ($userCurrency)',
                        hint: 'enter_amount'.tr,
                        icon: Icons.account_balance_wallet_rounded,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'enter_limit_warning'.tr;
                        }
                        final n = double.tryParse(v.trim());
                        if (n == null || n <= 0) return 'limit_greater_zero'.tr;
                        if (isEdit && n < _jarController.getSpent(jar.id)) {
                          return 'jar_limit_less_than_spent'.tr;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // So ngay
                    TextFormField(
                      controller: daysController,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      decoration: _inputDeco(
                        context: context,
                        label: 'number_of_days'.tr,
                        hint: '',
                        icon: Icons.calendar_today_rounded,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final d = int.tryParse(v.trim());
                        if (d == null || d <= 0) {
                          return 'days_greater_zero'.tr;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Nut tao
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                setSheetState(() => isSubmitting = true);
                                
                                bool success;
                                if (isEdit) {
                                  success = await _jarController.updateJar(
                                    jar: jar,
                                    name: nameController.text.trim(),
                                    limitAmount: double.parse(limitController.text.trim()),
                                    durationDays: int.tryParse(daysController.text.trim()) ?? 30,
                                    iconCodePoint: selectedIconCodePoint,
                                  );
                                } else {
                                  success = await _jarController.createJar(
                                    name: nameController.text.trim(),
                                    limitAmount: double.parse(limitController.text.trim()),
                                    durationDays: int.tryParse(daysController.text.trim()) ?? 30,
                                    currencyCode: userCurrency,
                                    iconCodePoint: selectedIconCodePoint,
                                  );
                                }
                                
                                setSheetState(() => isSubmitting = false);
                                if (success) {
                                  Get.back();
                                  Get.snackbar(
                                    'success'.tr,
                                    isEdit 
                                        ? '${'jar_updated_success'.tr} "${nameController.text.trim()}"'
                                        : '${'jar_created_success'.tr} "${nameController.text.trim()}"',
                                    backgroundColor: AppColor.primaryLight,
                                    colorText: AppColor.white,
                                    borderRadius: 12,
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryDark,
                          foregroundColor: AppColor.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: AppColor.white, strokeWidth: 2.5),
                              )
                            : Text(isEdit ? 'save'.tr : 'create_jar'.tr,
                                style: AppTypography.button),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: AppColor.transparent,
    );
  }

  InputDecoration _inputDeco({
    required BuildContext context,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    final colors = context.colors;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColor.primaryLight, size: 20),
      filled: true,
      fillColor: colors.field,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: AppColor.primaryLight, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.error, width: 2),
      ),
      errorStyle: const TextStyle(
        color: AppColor.error,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      errorMaxLines: 2,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    );
  }
}

class _JarIconOption {
  final IconData icon;
  final String label;
  const _JarIconOption(this.icon, this.label);
}
