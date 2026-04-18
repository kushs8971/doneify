class ValidationHelper {
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  static bool isValidPassword(String password) {
    return password.length > 3;
  }

  static bool isValidName(String name) {
    return name.length > 3;
  }
}
