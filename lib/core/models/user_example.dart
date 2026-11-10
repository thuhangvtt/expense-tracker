class UserExample {
  final String name;
  final String email;
  final String password;
  final String? photoUrl;
  const UserExample({
    required this.name,
    required this.email,
    required this.password,
    this.photoUrl,
});
  UserExample copyWith({
    String? name,
    String? email,
    String? password,
    String? photoUrl,
}){
    return UserExample(name: name??this.name, email: email??this.email, password: password??this.password, photoUrl: photoUrl??this.photoUrl,);
  
    }
    Map<String, dynamic> toMap(){
    return{
      'name':name,
      'email':email,
      'password':password,
      'photoUrl': photoUrl,
    };
    }
    factory UserExample.fromMap(Map<String, dynamic> map){
    return UserExample(name: map['name']??'', email: map['email']??'', password: map['password']??'', photoUrl: map['photoUrl']??'');
    }

}