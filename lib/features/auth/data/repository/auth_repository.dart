import 'dart:io';
import '../../../../core/models/users.dart';
import '../../../../core/models/auth_result.dart';

abstract class IAuthRepository {
  Future<AuthResult> login(String email, String password);

  Future<AuthResult> register(String email, String password, String name);

  Future<String?> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Stream<Users?> get authStateChanges;

  Users? get currentUser;

  String? getCurrentUid();

  Future<Users?> getUserById(String uid);

  Future<String> uploadProfileImage(File file, String uid);

  Future<void> updateProfilePhoto(String photoUrl);

  Future<void> updateSelectedCurrency(String currencyCode);
}