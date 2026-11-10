import 'dart:io';
import 'package:expense_tracker/core/constants/firebase_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import '../../../../core/models/users.dart';
import '../../../../core/models/auth_result.dart';
import '../../../../core/utils/error_handler.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Stream<Users?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      try {
        if (firebaseUser == null) return null;
        return await getUserById(firebaseUser.uid) ??
            Users(
              name: firebaseUser.displayName ?? '',
              email: firebaseUser.email ?? '',
              password: '',
            );
      } catch (e, stackTrace) {
        Get.log('Lỗi authStateChanges asyncMap: $e\n$stackTrace', isError: true);
        return null;
      }
    });
  }

  @override
  Users? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return Users(
      name: user.displayName ?? '',
      email: user.email ?? '',
      password: '',
    );
  }

  @override
  String? getCurrentUid() {
    return _auth.currentUser?.uid;
  }

  @override
  Future<AuthResult> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      Get.log('FirebaseAuthException login [${e.code}]: ${e.message}', isError: true);
      return AuthResult.failure(AppErrorHandler.getErrorMessage(e));
    } catch (e, stackTrace) {
      Get.log('Lỗi login AuthRepository: $e\n$stackTrace', isError: true);
      return AuthResult.failure('auth_generic_error'.tr);
    }
  }

  @override
  Future<AuthResult> register(String email, String password, String name) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await cred.user?.updateDisplayName(name.trim());

      if (cred.user != null) {
        final userModel = Users(
          name: name.trim(),
          email: email.trim(),
          password: '',
        );

        await _firestore.collection('users').doc(cred.user!.uid).set(userModel.toMap());
      }
      return AuthResult.success(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      Get.log('FirebaseAuthException register [${e.code}]: ${e.message}', isError: true);
      return AuthResult.failure(AppErrorHandler.getErrorMessage(e));
    } on FirebaseException catch (e) {
      Get.log('FirebaseException register [${e.code}]: ${e.message}', isError: true);
      return AuthResult.failure(AppErrorHandler.getErrorMessage(e));
    } catch (e, stackTrace) {
      Get.log('Lỗi register AuthRepository: $e\n$stackTrace', isError: true);
      return AuthResult.failure('auth_generic_error'.tr);
    }
  }

  @override
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      Get.log('FirebaseAuthException reset [${e.code}]: ${e.message}', isError: true);
      return AppErrorHandler.getErrorMessage(e);
    } catch (e, stackTrace) {
      Get.log('Lỗi sendPasswordResetEmail AuthRepository: $e\n$stackTrace', isError: true);
      return 'auth_generic_error'.tr;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e, stackTrace) {
      Get.log('Lỗi signOut AuthRepository: $e\n$stackTrace', isError: true);
      rethrow;
    }
  }

  @override
  Future<Users?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection(FirebaseConstants.usersCollection).doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return Users.fromMap(doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      Get.log('FirebaseException getUserById: ${e.code} - ${e.message}', isError: true);
      return null;
    } catch (e, stackTrace) {
      Get.log('Lỗi getUserById: $e\n$stackTrace', isError: true);
      return null;
    }
  }

  @override
  ///upload ảnh lên firestorage, lưu giữ ảnh
  Future<String> uploadProfileImage(File file, String uid) async {
    try {
      final Reference ref = _storage
          .ref()
          .child(FirebaseConstants.imagesCollection)
          .child('$uid.jpg');

      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      Get.log('FirebaseException uploadProfileImage: ${e.code} - ${e.message}', isError: true);
      rethrow;
    } catch (e, stackTrace) {
      Get.log('Lỗi uploadProfileImage: $e\n$stackTrace', isError: true);
      rethrow;
    }
  }
/// lấy ảnh từ firestorage update vào firestore của users
  @override
  Future<void> updateProfilePhoto(String photoUrl) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _firestore.collection(FirebaseConstants.usersCollection).doc(uid).update({
          'photoUrl': photoUrl,
        });
      }
    } on FirebaseException catch (e) {
      Get.log('FirebaseException updateProfilePhoto: ${e.code} - ${e.message}', isError: true);
      rethrow;
    } catch (e, stackTrace) {
      Get.log('Lỗi updateProfilePhoto: $e\n$stackTrace', isError: true);
      rethrow;
    }
  }

  @override
  Future<void> updateSelectedCurrency(String currencyCode) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _firestore.collection(FirebaseConstants.usersCollection).doc(uid).update({
          'selectedCurrency': currencyCode,
        });
      }
    } on FirebaseException catch (e) {
      Get.log('FirebaseException updateSelectedCurrency: ${e.code} - ${e.message}', isError: true);
      rethrow;
    } catch (e, stackTrace) {
      Get.log('Lỗi updateSelectedCurrency: $e\n$stackTrace', isError: true);
      rethrow;
    }
  }
}