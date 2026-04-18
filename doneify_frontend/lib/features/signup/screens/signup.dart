import 'dart:developer';

import 'package:doneify_reimagined/core/constants/placeholders.dart';
import 'package:doneify_reimagined/core/helper_functions.dart/validation_helper.dart';
import 'package:doneify_reimagined/core/models/authentication_body.dart';
import 'package:doneify_reimagined/core/models/user_model.dart';
import 'package:doneify_reimagined/core/providers/user_model_provider.dart';
import 'package:doneify_reimagined/core/widgets/gradient_elevated_button.dart';
import 'package:doneify_reimagined/core/widgets/toast_helper.dart';
import 'package:doneify_reimagined/features/home/screens/home.dart';
import 'package:doneify_reimagined/features/signup/data/repository/signup_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/field_label.dart';
import '../../login/screens/login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool showPassword = false;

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
                    const FieldLabel(title: 'Name'),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: 'Enter Name'),
                    ),
                    const SizedBox(height: 20),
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
                      obscureText: !showPassword,
                      controller: passwordController,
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
                                setState(() {
                                  isLoading = true;
                                });

                                final name = nameController.text.trim();
                                final email = emailController.text.trim();
                                final password = passwordController.text.trim();

                                if (name.isEmpty ||
                                    email.isEmpty ||
                                    password.isEmpty) {
                                  ToastHelper.show('Please Fill All Fields');
                                  return;
                                }

                                if (!ValidationHelper.isValidName(name)) {
                                  ToastHelper.show(
                                    'Name must be more than 3 characters',
                                  );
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

                                final response = await SignupRepository.signup(
                                  body: AuthenticationBody(
                                    name: name,
                                    email: email,
                                    password: password,
                                  ),
                                );

                                if (response.code == 201) {
                                  const storage = FlutterSecureStorage();

                                  await storage.write(
                                    key: 'token',
                                    value: response.data!.accessToken,
                                  );
                                  await storage.write(
                                    key: 'user_id',
                                    value: response.data!.user!.id,
                                  );
                                  await storage.write(
                                    key: 'refresh_token',
                                    value: response.data!.refreshToken,
                                  );

                                  if (context.mounted) {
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
                                    ToastHelper.show('Account Created 🥳');

                                    Navigator.pushReplacement(
                                      context,
                                      CupertinoPageRoute(
                                        builder: (context) => const Home(),
                                      ),
                                    );
                                  }
                                } else {
                                  ToastHelper.show(
                                    response.message ??
                                        Placeholders.somethingWentWrong,
                                  );
                                }
                              } catch (error, stacktrace) {
                                log('Error Here - $error - $stacktrace');
                                ToastHelper.show(error.toString());
                              } finally {
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            },
                            title: 'Signup',
                            isLoading: isLoading,
                          ),
                          const SizedBox(height: 5),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (context) => const Login(),
                                ),
                              );
                            },
                            style: ButtonStyle(
                              overlayColor: WidgetStateProperty.all(
                                AppColors.primary.withAlpha(25),
                              ),
                            ),
                            child: Text(
                              'Been here before? Welcome back!',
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
