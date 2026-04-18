import 'package:doneify_reimagined/core/helper_functions.dart/jwt_helper.dart';
import 'package:doneify_reimagined/core/models/refresh_token_body.dart';
import 'package:doneify_reimagined/core/repository/refresh_token_repository.dart';
import 'package:doneify_reimagined/core/theme/app_colors.dart';
import 'package:doneify_reimagined/features/home/screens/home.dart';
import 'package:doneify_reimagined/features/login/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  bool _isCircleDone = false;

  late AnimationController _textController;
  late AnimationController _circleController;

  late Animation<double> _textAnim;
  late Animation<double> _circleAnim;

  Future<void> _navigate() async {
    const storage = FlutterSecureStorage();
    final accessToken = await storage.read(key: 'token');
    final refreshToken = await storage.read(key: 'refresh_token');

    if (!mounted) return;

    if (accessToken == null || refreshToken == null) {
      _navigateTo(const Login());
      return;
    }

    final isExpired = JwtHelper.isTokenExpired(accessToken);

    if (!isExpired) {
      _navigateTo(const Home());
      return;
    }

    try {
      final response = await RefreshTokenRepository.refreshToken(
        RefreshTokenBody(refreshToken: refreshToken),
      );

      if (response.code == 200 && response.data != null) {
        await storage.write(
          key: 'token',
          value: response.data!.accessToken ?? '',
        );
        await storage.write(
          key: 'refresh_token',
          value: response.data!.refreshToken ?? '',
        );

        _navigateTo(const Home());
      } else {
        _navigateTo(const Login());
      }
    } catch (e) {
      _navigateTo(const Login());
    }
  }

  void _navigateTo(Widget screen) {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  void initState() {
    super.initState();

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _textAnim = Tween<double>(
      begin: -1,
      end: 0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _circleAnim = Tween<double>(begin: -1, end: 0).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeOutQuart),
    );

    _startFlow();
  }

  Future<void> _startFlow() async {
    await _textController.forward();

    await _circleController.forward();

    if (!mounted) return;

    setState(() {
      _isCircleDone = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    await _navigate();
  }

  @override
  void dispose() {
    _textController.dispose();
    _circleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _circleAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _circleAnim.value * height),
                  child: child,
                );
              },
              child: AnimatedContainer(
                curve: Curves.easeInOut,
                duration: const Duration(milliseconds: 900),
                height: _isCircleDone ? height : 50,
                width: _isCircleDone ? width : 50,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(
                    _isCircleDone ? 0 : height * 0.5,
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _textAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _textAnim.value * height),
                  child: child,
                );
              },
              child: AnimatedDefaultTextStyle(
                curve: Curves.easeInOut,
                duration: const Duration(milliseconds: 800),
                style: TextStyle(
                  fontSize: height * 0.04,
                  fontWeight: FontWeight.bold,
                  color: _isCircleDone ? Colors.white : Colors.black,
                ),
                child: const Text('Doneify'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
