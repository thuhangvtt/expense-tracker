import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/users.dart';
import '../../../core/utils/error_handler.dart';
import '../../currency/presentation/currency_selection_screen.dart';
import '../data/repository/auth_repository.dart';
import '../presentation/login_screen.dart';

class AuthController extends GetxController {
  final IAuthRepository _authRepository;

  final RxBool isSelected = false.obs;

  final Rx<Users?> currentUser = Rx<Users?>(null);
  final RxBool isLoading = false.obs;
  final RxDouble progress = 0.0.obs;

  AuthController({
    required this._authRepository,
  });

  @override
  void onInit() {
    super.onInit();
    try {
      _authRepository.authStateChanges.listen(
        (user) {
          currentUser.value = user;
        },
        onError: (e, stackTrace) {
          Get.log('Lỗi authStateChanges: $e\n$stackTrace', isError: true);
        },
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi khởi tạo AuthController: $e\n$stackTrace', isError: true);
    }
  }

  // Login
  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      final result = await _authRepository.login(email.trim(), password);
      if (!result.isSuccess) {
        Get.snackbar(
          'error'.tr,
          result.error ?? 'auth_generic_error'.tr,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        final uid = result.uid;
        if (uid != null) {
          final user = await _authRepository.getUserById(uid);
          if (user != null) currentUser.value = user;
        }
        Get.snackbar(
          'success'.tr,
          'login_success'.tr,
          snackPosition: SnackPosition.TOP,
        );
        Get.offAll(() => const CurrencySelectionScreen());
      }
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException login: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on TimeoutException catch (e, stackTrace) {
      Get.log('TimeoutException login: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_timeout'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi login AuthController: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'auth_generic_error'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Register
  Future<void> register(String email, String password, String name) async {
    isLoading.value = true;
    try {
      final result =
          await _authRepository.register(email.trim(), password, name.trim());
      if (!result.isSuccess) {
        Get.snackbar(
          'error'.tr,
          result.error ?? 'auth_generic_error'.tr,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        final uid = result.uid;
        if (uid != null) {
          final user = await _authRepository.getUserById(uid);
          if (user != null) currentUser.value = user;
        }
        Get.snackbar(
          'success'.tr,
          'register_success'.tr,
          snackPosition: SnackPosition.TOP,
        );
        Get.offAll(() => const CurrencySelectionScreen());
      }
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException register: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on TimeoutException catch (e, stackTrace) {
      Get.log('TimeoutException register: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_timeout'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi register AuthController: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'auth_generic_error'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    isLoading.value = true;
    try {
      final error = await _authRepository.sendPasswordResetEmail(email.trim());
      if (error != null) {
        Get.snackbar(
          'error'.tr,
          error,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'success'.tr,
          'password_reset_sent'.tr,
          snackPosition: SnackPosition.TOP,
        );
      }
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException resetPassword: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on TimeoutException catch (e, stackTrace) {
      Get.log('TimeoutException resetPassword: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_timeout'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi resetPassword AuthController: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'auth_generic_error'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    isLoading.value = true;
    try {
      await _authRepository.signOut();
      currentUser.value = null;
      Get.offAll(() => const LoginScreen());
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException signOut: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi signOut AuthController: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'error_sign_out'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }
  // Upload Profile Picture
  Future<void> uploadProfilePicture(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    XFile? image;
    try {
      image = await picker.pickImage(source: source, imageQuality: 50);
    } on PlatformException catch (e, stackTrace) {
      Get.log('PlatformException pickImage: ${e.message}\n$stackTrace', isError: true);
      AppErrorHandler.showError(e, stackTrace: stackTrace);
      return;
    } catch (e, stackTrace) {
      Get.log('Lỗi pickImage: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'profile_photo_update_failed'.tr,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (image == null) return;

    isLoading.value = true;
    try {
      final String uid = _authRepository.getCurrentUid() ?? '';
      if (uid.isEmpty) {
        Get.snackbar(
          'error'.tr,
          'user_not_logged_in'.tr,
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      final File file = File(image.path);
      final downloadUrl = await _authRepository.uploadProfileImage(file, uid);
      await _authRepository.updateProfilePhoto(downloadUrl);

      // Update local state
      if (currentUser.value != null) {
        currentUser.value = currentUser.value!.copyWith(photoUrl: downloadUrl);
      }

      Get.snackbar(
        'success'.tr,
        'profile_photo_updated'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException uploadProfilePicture: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi uploadProfilePicture: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'profile_photo_update_failed'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get current user UID
  String? get currentUid => _authRepository.getCurrentUid();

  // Update selected currency
  Future<void> updateSelectedCurrency(String currencyCode) async {
    isLoading.value = true;
    try {
      await _authRepository.updateSelectedCurrency(currencyCode);
      if (currentUser.value != null) {
        currentUser.value =
            currentUser.value!.copyWith(selectedCurrency: currencyCode);
      }
      Get.snackbar(
        'success'.tr,
        'currency_updated'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on SocketException catch (e, stackTrace) {
      Get.log('SocketException updateSelectedCurrency: $e\n$stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi updateSelectedCurrency: $e\n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'currency_update_failed'.tr,
        stackTrace: stackTrace,
      );
    } finally {
      isLoading.value = false;
    }
  }
}