import 'package:doneify_reimagined/core/providers/user_model_provider.dart';
import 'package:doneify_reimagined/core/theme/app_theme.dart';
import 'package:doneify_reimagined/features/home/provider/tasks_filter_provider.dart';
import 'package:doneify_reimagined/features/splash/screens/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserModelProvider()),
        ChangeNotifierProvider(create: (_) => TasksFilterProvider()),
      ],
      child: MaterialApp(theme: theme(context), home: const Splash()),
    );
  }
}
