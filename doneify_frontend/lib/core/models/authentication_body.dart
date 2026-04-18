class AuthenticationBody {
  String? name;
  String email;
  String password;

  AuthenticationBody({this.name, required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      'email': email,
      'password': password,
    };
  }
}
