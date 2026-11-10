import 'dart:developer' as Get;
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/core/constants/firebase_constants.dart';
import 'package:expense_tracker/core/models/auth_result.dart';
import 'package:expense_tracker/features/auth_test/data/auth_repository.dart';
import 'package:expense_tracker/features/auth_test/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AuthRepositoryImpl implements IAuthRepository{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  @override
  Future<AuthResult> login(String email, String password) async{
    try{
      final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      final uid = cred.user?.uid;
      if(uid != null){
        return AuthResult.success(uid);
      }else{
        return AuthResult.failure("Da co loi xay ra");
      }
    }on FirebaseException catch(e){
      Get.log('${e.code}, ${e.message}', error:true);
      return AuthResult.failure("loi xay ra");
    } catch (e, stackTrace){
      Get.log('${e}, ${stackTrace}', error:true);
      return AuthResult.failure("loi");
    }
  }
  @override
  Future<AuthResult> register(String name, String email, String password) async{
    try{
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      await cred.user?.updateDisplayName(name.trim());
      if(cred.user != null){
        final userModel = UserModel(name: name.trim(), email: email.trim(), password: '');
        await _firestore.collection(FirebaseConstants.usersCollection).doc(cred.user!.uid).set(userModel.toMap());

      }
      return AuthResult.success(cred.user!.uid);

    }on FirebaseAuthException catch(e){
      Get.log('${e.code}, ${e.message}', error: true);
      return AuthResult.failure("jkkjjk");
    } on FirebaseException catch(e){
      Get.log('${e.code}, ${e.message}', error: true);
      return AuthResult.failure('error');
    } catch(e, stackTrace){
      Get.log('$e, $stackTrace', error: true);
      return AuthResult.failure("faasdad");
    }
  }
  @override
  Future<UserModel?> getUserById(String uid) async{
    try{
      final doc = await _firestore.collection(FirebaseConstants.usersCollection).doc(uid).get();
      if(doc.exists && doc.data() != null){
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    }on FirebaseException catch(e){
      Get.log('${e.code}, ${e.message}', error: true);
      return null;
    } catch(e, stackTrace){
      Get.log('$e/n$stackTrace', error: true);
      return null;
    }
  }
  @override
  Future<String> uploadProfileImage(File file, String uid) async{
    try{
      final Reference ref =  _firebaseStorage.ref().child(FirebaseConstants.imagesCollection).child('$uid.jpg');
      final UploadTask uploadTask= ref.putFile(file);
      final TaskSnapshot taskSnapshot = await uploadTask;
      return taskSnapshot.ref.getDownloadURL();
    } on FirebaseException catch (e){
      Get.log('${e.code}, ${e.message}', error: true);
      rethrow;
    } catch (e, stackTrace){
      Get.log('$e/n$stackTrace', error: true);
      rethrow;
    }
  }
  @override
  UserModel? get CurrentUser{
    final user = _auth.currentUser;
    if(user == null) return null;
    return UserModel(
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
  Future<void> updateProfilePhoto(String photoUrl)async{
    try{
      final uid = _auth.currentUser?.uid;
      if(uid != null){
        await _firestore.collection(FirebaseConstants.usersCollection).doc(uid).update(
            {'photoUrl':photoUrl});
      }
    }on FirebaseException catch (e){
      Get.log('loi firebaseException updateprofilePhoto:${e.code}, ${e.message}', error: true);
      rethrow;
    } catch(e, stackTrace){
      Get.log('Loi UpdateProfilePhoto: $e/n$stackTrace', error: true);
      rethrow;
    }
  }
}