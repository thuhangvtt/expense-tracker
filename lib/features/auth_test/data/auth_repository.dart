import 'dart:io';

import 'package:expense_tracker/core/models/auth_result.dart';
import 'package:expense_tracker/features/auth_test/models/user_model.dart';

abstract class IAuthRepository{
  Future<AuthResult> login(String email, String password);
  Future<AuthResult> register(String name, String email, String password);
  Future<UserModel?> getUserById(String uid);
  Future<String> uploadProfileImage(File file, String uid);
  Future<void> updateProfilePhoto(String photoUrl);
  UserModel? get CurrentUser;
  String? getCurrentUid();


}