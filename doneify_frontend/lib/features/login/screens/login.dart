import 'package:doneify_reimagined/core/constants/app_images.dart';
import 'package:doneify_reimagined/core/constants/app_texts.dart';
import 'package:doneify_reimagined/core/constants/placeholders.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/validation_helper.dart';
import 'package:doneify_reimagined/core/models/authentication_body.dart';
import 'package:doneify_reimagined/core/models/user_model.dart';
import 'package:doneify_reimagined/core/providers/user_model_provider.dart';
import 'package:doneify_reimagined/core/widgets/field_label.dart';
import 'package:doneify_reimagined/core/widgets/gradient_elevated_button.dart';
import 'package:doneify_reimagined/core/widgets/toast_helper.dart';
import 'package:doneify_reimagined/features/home/screens/home.dart';
import 'package:doneify_reimagined/features/login/data/repositories/login_repository.dart';
import 'package:doneify_reimagined/features/signup/screens/signup.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool showPassword = false;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;

    return AbsorbPointer(
      absorbing: isLoading,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(color: AppColors.primary),
                    child: ShaderMask(
                      shaderCallback: (rect) {
                        return LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withAlpha(0),
                            Colors.black.withAlpha(255),
                          ],
                        ).createShader(rect);
                      },
                      blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        AppImages.doodle,
                        width: double.maxFinite,
                        fit: BoxFit.fitWidth,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                      ),
                      child: Text(
                        AppTexts.doneify.toUpperCase(),
                        style: TextStyle(
                          height: 0.6,
                          fontSize: height * 0.05,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const FieldLabel(title: 'Email'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        hintText: 'Enter Email',
                      ),
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel(title: 'Password'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: passwordController,
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        hintText: 'Enter Password',
                        isDense: true,
                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                          child: Icon(
                            showPassword
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: height * 0.02,
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).padding.bottom,
                      ),
                      child: Column(
                        children: [
                          CustomGradientButton(
                            onPressed: () async {
                              try {
                                setState(() => isLoading = true);
                                final email = emailController.text.trim();
                                final password = passwordController.text.trim();

                                if (email.isEmpty || password.isEmpty) {
                                  ToastHelper.show('Please Fill Both Fields');
                                  return;
                                }

                                if (!ValidationHelper.isValidEmail(email)) {
                                  ToastHelper.show('Enter a valid email');
                                  return;
                                }

                                if (!ValidationHelper.isValidPassword(
                                  password,
                                )) {
                                  ToastHelper.show(
                                    'Password must be more than 3 characters',
                                  );
                                  return;
                                }
                                final response = await LoginRepository.login(
                                  body: AuthenticationBody(
                                    email: email,
                                    password: password,
                                  ),
                                );

                                if (response.code == 200 &&
                                    response.data != null) {
                                  const storage = FlutterSecureStorage();

                                  await storage.write(
                                    key: 'token',
                                    value: response.data?.accessToken ?? '',
                                  );
                                  await storage.write(
                                    key: 'user_id',
                                    value: response.data?.user?.id ?? '',
                                  );
                                  await storage.write(
                                    key: 'refresh_token',
                                    value: response.data!.refreshToken,
                                  );

                                  if (!mounted) return;

                                  final userProvider = context
                                      .read<UserModelProvider>();

                                  userProvider.setUserModel(
                                    UserModel(
                                      id: response.data?.user?.id,
                                      name: response.data?.user?.name,
                                      email: response.data?.user?.email,
                                      todoCounts: response.data?.todoCounts,
                                    ),
                                  );

                                  ToastHelper.show('Logged In 🥳');

                                  if (!mounted) return;

                                  Navigator.of(context).pushAndRemoveUntil(
                                    CupertinoPageRoute(
                                      builder: (_) => const Home(),
                                    ),
                                    (route) => false,
                                  );
                                } else {
                                  ToastHelper.show(
                                    response.message ??
                                        Placeholders.somethingWentWrong,
                                  );
                                }
                              } catch (error) {
                                ToastHelper.show(error.toString());
                              } finally {
                                if (mounted) {
                                  setState(() => isLoading = false);
                                }
                              }
                            },
                            title: 'Login',
                            isLoading: isLoading,
                          ),
                          const SizedBox(height: 5),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (context) => const Signup(),
                                ),
                              );
                            },
                            style: ButtonStyle(
                              overlayColor: WidgetStateProperty.all(
                                AppColors.primary.withAlpha(25),
                              ),
                            ),
                            child: Text(
                              'New here? Let\'s make it official!',
                              style: TextStyle(
                                fontSize: height * 0.016,
                                fontWeight: FontWeight.w300,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
