import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AppErrorHandler {
  static String getErrorMessage(dynamic error, {String? defaultMessage}) {
    if (error == null) {
      return defaultMessage ?? 'error_generic'.tr;
    }

    if (error is FirebaseAuthException) {
      return _getFirebaseAuthMessage(error);
    }

    if (error is FirebaseException) {
      return _getFirebaseMessage(error);
    }

    if (error is DioException) {
      return _getDioMessage(error);
    }

    if (error is SocketException) {
      return 'error_network'.tr;
    }

    if (error is TimeoutException) {
      return 'error_timeout'.tr;
    }

    if (error is FormatException) {
      return 'error_format_invalid'.tr;
    }

    if (error is PlatformException) {
      return error.message ?? 'error_platform'.tr;
    }

    if (error is String) {
      return error.tr;
    }

    return defaultMessage ?? 'error_generic'.tr;
  }

  static void showError(
    dynamic error, {
    String? defaultMessage,
    StackTrace? stackTrace,
  }) {
    final message = getErrorMessage(error, defaultMessage: defaultMessage);
    Get.log('Lỗi hệ thống: $error\n$stackTrace', isError: true);
    Get.snackbar(
      'error'.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
  }

  static String _getFirebaseAuthMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
        return 'auth_invalid_credential'.tr;
      case 'user-not-found':
        return 'auth_user_not_found'.tr;
      case 'wrong-password':
        return 'auth_wrong_password'.tr;
      case 'invalid-email':
        return 'auth_invalid_email'.tr;
      case 'email-already-in-use':
        return 'auth_email_already_in_use'.tr;
      case 'weak-password':
        return 'auth_weak_password'.tr;
      case 'network-request-failed':
        return 'error_network'.tr;
      case 'user-disabled':
        return 'auth_user_disabled'.tr;
      case 'too-many-requests':
        return 'auth_too_many_requests'.tr;
      case 'operation-not-allowed':
        return 'auth_operation_not_allowed'.tr;
      case 'requires-recent-login':
        return 'auth_requires_recent_login'.tr;
      case 'credential-already-in-use':
        return 'auth_credential_already_in_use'.tr;
      case 'account-exists-with-different-credential':
        return 'auth_account_exists_different_credential'.tr;
      default:
        return error.message ?? 'auth_generic_error'.tr;
    }
  }

  static String _getFirebaseMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'error_permission_denied'.tr;
      case 'unavailable':
        return 'error_service_unavailable'.tr;
      case 'not-found':
        return 'error_not_found'.tr;
      case 'already-exists':
        return 'error_already_exists'.tr;
      case 'resource-exhausted':
        return 'error_quota_exceeded'.tr;
      case 'deadline-exceeded':
        return 'error_timeout'.tr;
      case 'cancelled':
        return 'error_cancelled'.tr;
      case 'unauthenticated':
        return 'error_unauthenticated'.tr;
      case 'object-not-found':
        return 'error_file_not_found'.tr;
      case 'unauthorized':
        return 'error_unauthorized'.tr;
      case 'retry-limit-exceeded':
        return 'error_retry_limit_exceeded'.tr;
      default:
        return error.message ?? 'error_generic'.tr;
    }
  }

  static String _getDioMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'error_connection_timeout'.tr;
      case DioExceptionType.badResponse:
        return 'error_server_response'.tr;
      case DioExceptionType.connectionError:
        return 'error_cannot_connect_server'.tr;
      case DioExceptionType.badCertificate:
        return 'error_bad_certificate'.tr;
      case DioExceptionType.cancel:
        return 'error_cancelled'.tr;
      case DioExceptionType.unknown:
      default:
        if (error.error is SocketException) {
          return 'error_network'.tr;
        }
        return 'error_generic'.tr;
    }
  }
}
