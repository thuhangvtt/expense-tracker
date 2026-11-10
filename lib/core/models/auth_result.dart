
class AuthResult {
  final String? error;
  final String? uid;

  const AuthResult({this.error, this.uid});

  bool get isSuccess => error == null && uid != null;

  factory AuthResult.success(String uid) => AuthResult(uid: uid);
  factory AuthResult.failure(String error) => AuthResult(error: error);
}
