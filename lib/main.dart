import 'package:expense_tracker/features/auth/domain/auth_controller.dart';
import 'package:expense_tracker/features/theme/domain/theme_controller.dart';
import 'package:expense_tracker/features/translation/domain/translation_controller.dart';
import 'package:expense_tracker/features/welcome/presentation/welcome_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'firebase_options.dart';
import 'features/auth/data/repository/auth_repository.dart';
import 'features/auth/data/repository/auth_repository_impl.dart';
import 'features/translation/data/app_translations.dart';
import 'widgets/app_theme.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'features/transaction/domain/transaction_controller.dart';
import 'features/transaction/data/repository/transaction_repository_impl.dart';
import 'features/jar/domain/jar_controller.dart';
import 'features/jar/data/repository/jar_repository_impl.dart';
import 'core/models/category.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Get.put<IAuthRepository>(AuthRepositoryImpl());
  Get.put(AuthController(authRepository: Get.find()));
  Get.put(TransactionController(
    initialType: TransactionType.expense,
    repository: TransactionRepositoryImpl(),
  ));
  Get.put(JarController(repository: JarRepositoryImpl()));
  Get.put(ThemeController());
  Get.put(TranslationController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final transCtrl = Get.find<TranslationController>();

    return Obx(() => GetMaterialApp(
          title: 'Expense Tracker',
          debugShowCheckedModeBanner: false,
          translations: AppTranslations(),
          locale: transCtrl.locale.value,
          fallbackLocale: const Locale('vi', 'VN'),
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeCtrl.themeMode.value,
          home: const WelcomeScreen(),
        ));
  }
}
