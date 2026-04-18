import 'package:doneify_reimagined/core/providers/user_model_provider.dart';
import 'package:doneify_reimagined/features/login/screens/login.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class LogoutHelper {
  static Future<void> logout(BuildContext context) async {
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
    if (!context.mounted) return;
    context.read<UserModelProvider>().clear();
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (context) => const Login()),
    );
  }
}
