import 'dart:async';
import 'dart:io';
import 'package:expense_tracker/core/utils/error_handler.dart';
import 'package:expense_tracker/features/auth_test/data/auth_repository.dart';
import 'package:expense_tracker/features/auth_test/models/user_model.dart';
import 'package:expense_tracker/features/currency/presentation/currency_selection_screen.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AuthController extends GetxController{
  final IAuthRepository _authRepository;
  final RxBool isLoading = false.obs;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool obscurePassword = true.obs;

  AuthController({
    required this._authRepository,
});
  Future<void> login(String email, String password) async{
    try{
      final result = await _authRepository.login(email, password);
      if(!result.isSuccess){
        Get.snackbar(
            'err_jjad'.tr,
            result.error?? 'auth_generic_error'.tr,
          snackPosition: SnackPosition.TOP,
        );

      }else{
        final uid = result.uid;
        if(uid != null){
          final userModel = await _authRepository.getUserById(uid);
          if(userModel != null) currentUser.value = userModel;
        }
        Get.snackbar(
          'susscess'.tr,
          'sussess_login'.tr,
          snackPosition: SnackPosition.TOP
        );
        Get.offAll(()=> CurrencySelectionScreen());

      }
    }on SocketException catch(e, stackTrace){
      Get.log('$e\n$stackTrace', isError: true);
      Get.snackbar(
          "error".tr,
          'error_timout'.tr,

      );

    }finally{
      isLoading.value = false;
    }
  }
  Future<void> register(String name, String email, String password)async{
    isLoading.value = true;
    try{
      final result = await _authRepository.register(name, email, password);
      if(!result.isSuccess){
        Get.snackbar(
            "error".tr,
            "wef".tr,
        );

      }else{
        final uid = result.uid;
        if(uid != null){
          final userModel = await _authRepository.getUserById(uid);
          if(userModel != null){
            currentUser.value = userModel;
          }
        }
        Get.snackbar(
            "sussess".tr,
          "register_sucess".tr,
        );
        Get.offAll(() => CurrencySelectionScreen());
      }
    }on SocketException catch(e, stackTrace){
      Get.log('$e/n $stackTrace}', isError: true);
      Get.snackbar(
          'error'.tr,
          'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } on TimeoutException catch(e, stackTrace){
      Get.log('$e/n $stackTrace', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_timout'.tr,
        snackPosition: SnackPosition.TOP,
      );
    }catch (e, stackTrace){
      Get.log('$e/n $stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'jkad'.tr,
        stackTrace: stackTrace,
      );
    }finally{
      isLoading.value = false;
    }
  }
  Future<XFile?> _pickImage(ImageSource source) async{
    final ImagePicker picker = ImagePicker();
    try{
      return await picker.pickImage(source: source, imageQuality: 50);
    }on PlatformException catch(e, stackTrace){
      Get.log('loi platformException: $e/n$stackTrace', isError: true);
      return null;
    }catch(e, stackTrace){
      Get.log('loi: $e/n$stackTrace', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'jkad'.tr,
        stackTrace: stackTrace,
      );
    }
    return null;
  }
  Future<void> _uploadAndUpdateProfile(File file) async{
    try{
      final String uid = _authRepository.getCurrentUid() ?? '';

      if(uid.isEmpty){
        Get.snackbar('error'.tr, 'error_uploadprofile'.tr, snackPosition: SnackPosition.TOP);
      }
      final downloadUrl = await _authRepository.uploadProfileImage(file, uid);
      await _authRepository.updateProfilePhoto(downloadUrl);
      if(currentUser.value != null){
        currentUser.value = currentUser.value!.copyWith(photoUrl: downloadUrl);
      }
      Get.snackbar(
        'success'.tr,
        'profile_photo_updated'.tr,
        snackPosition: SnackPosition.TOP,
      );
    }on SocketException catch (e, stackTrace) {
      Get.log('SocketException: $e', isError: true);
      Get.snackbar(
        'error'.tr,
        'error_network'.tr,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e, stackTrace) {
      Get.log('Lỗi upload: $e', isError: true);
      AppErrorHandler.showError(
        e,
        defaultMessage: 'profile_photo_update_failed'.tr,
        stackTrace: stackTrace,
      );
    }
  }
  Future<void> pickAndUpdatePhoto(ImageSource source) async{
    final image = await _pickImage(source);
    if (image == null) return;
    try{
      isLoading.value = true;
      await _uploadAndUpdateProfile(File(image.path));
    } finally{
      isLoading.value = false;
    }
  }
 }

