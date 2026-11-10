class Users {
  final String name;
  final String email;
  final String password;
  final String? photoUrl;
  final String? selectedCurrency;

  const Users({
    required this.name,
    required this.email,
    required this.password,
    this.photoUrl,
    this.selectedCurrency,
  });

  Users copyWith({
    String? name,
    String? email,
    String? password,
    String? photoUrl,
    String? selectedCurrency,
  }) {
    return Users(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      photoUrl: photoUrl ?? this.photoUrl,
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'photoUrl': photoUrl,
      'selectedCurrency': selectedCurrency,
    };
  }

  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      photoUrl: map['photoUrl'],
      selectedCurrency: map['selectedCurrency'],
    );
  }
}
