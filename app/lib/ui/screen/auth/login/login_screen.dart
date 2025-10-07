import 'package:app/flow/app_routes.dart';
import 'package:app/ui/widget/google_sign_in_button.dart';
import 'package:app/ui/widget/text_input_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';
import 'login_view_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    checkNavigation();
  }

  void checkNavigation() async {
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.home);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginViewModelProvider);
    final loginViewModel = ref.read(loginViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.secondaryBackgroundColor.shade50,
      body: Stack(
        children: [
          ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        AppText.app_name,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontFamily: 'Serif'),
                      ),
                      const SizedBox(height: 24),
                      TextInputField(
                        controller: emailController,
                        hint: AppText.input_text_email_hint,
                        type: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email),
                      ),
                      TextInputField(
                        controller: passwordController,
                        hint: AppText.input_text_password_hint,
                        type: TextInputType.visiblePassword,
                        prefixIcon: const Icon(Icons.lock),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          AppText.common_btn_forget_password,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.primaryColor),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton(
                                onPressed: () {
                                  if (emailController.text.isEmpty ||
                                      passwordController.text.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          AppText.empty_email_password_message,
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  loginViewModel.signInWithEmailAndPassword(
                                    email: emailController.text,
                                    password: passwordController.text,
                                    onSuccess: () => context.go(AppRoutes.home),
                                  );

                                  if (loginState.errorMessage!.isNotEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(loginState.errorMessage!),
                                      ),
                                    );
                                    return;
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.secondaryBackgroundColor,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text(AppText.common_btn_login),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Expanded(
                            child: Divider(
                              color: AppColors.primaryDisabledColor,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text('OR'),
                          ),
                          Expanded(
                            child: Divider(
                              color: AppColors.primaryDisabledColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: GoogleSignInButton(
                              onTap: () {
                                loginViewModel.signInWithGoogle(() {
                                  context.go(AppRoutes.home);
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppText.no_account_title,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              TextButton(
                                onPressed: () {
                                  context.go(AppRoutes.signUp);
                                },
                                child: Text(
                                  AppText.common_btn_sign_up,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(color: AppColors.primaryColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (loginState.isLoading)
            Container(
              height: double.infinity,
              width: double.infinity,
              color: Colors.white70,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            ),
        ],
      ),
    );
  }
}
