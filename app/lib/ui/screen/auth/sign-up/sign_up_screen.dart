import 'package:app/flow/app_routes.dart';
import 'package:app/ui/screen/auth/sign-up/sign_up_view_model.dart';
import 'package:app/ui/widget/text_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final signUpState = ref.watch(signUpProvider);
    final viewModel = ref.read(signUpProvider.notifier);

    ref.listen<SignUpState>(signUpProvider, (prev, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.secondaryBackgroundColor.shade50,
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(
              child: Column(
                children: [
                  SizedBox(height: 24),
                  Text(
                    AppText.app_name,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(fontFamily: 'Serif'),
                  ),
                  SizedBox(height: 24),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Coming Soon')),
                      );
                    },
                    child: CircleAvatar(
                      radius: 80,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  TextInputField(
                    controller: _nameController,
                    hint: AppText.input_text_name_hint,
                    type: TextInputType.text,
                    prefixIcon: Icon(Icons.person),
                  ),
                  TextInputField(
                    controller: _contactController,
                    hint: AppText.input_text_contact_hint,
                    type: TextInputType.phone,
                    prefixIcon: Icon(Icons.phone),
                  ),
                  TextInputField(
                    controller: _emailController,
                    hint: AppText.input_text_email_hint,
                    type: TextInputType.emailAddress,
                    prefixIcon: Icon(Icons.email),
                  ),
                  TextInputField(
                    controller: _passwordController,
                    hint: AppText.input_text_password_hint,
                    type: TextInputType.visiblePassword,
                    prefixIcon: Icon(Icons.lock),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            onPressed:
                                signUpState.isLoading
                                    ? null
                                    : () => createAccount(viewModel),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.secondaryBackgroundColor,
                              foregroundColor: AppColors.primaryForegroundColor,
                            ),
                            child:
                                signUpState.isLoading
                                    ? const CircularProgressIndicator(
                                      color: AppColors.primaryColor,
                                    )
                                    : const Text(AppText.common_btn_sign_up),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(AppText.already_account_title),
                          TextButton(
                            onPressed: () {
                              context.go(AppRoutes.login);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  AppColors.secondaryBackgroundColor,
                            ),
                            child: const Text(AppText.common_btn_login),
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
    );
  }

  void createAccount(SignUpViewModel viewModel) async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _contactController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppText.empty_fields_message)),
      );
      return;
    }

    if (!viewModel.isPasswordValid(_passwordController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppText.invalid_password_message)),
      );
      return;
    }

    final success = await viewModel.signUp(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (success) {
      viewModel.createUserAccount(
        _emailController.text,
        _nameController.text,
        _contactController.text,
      );
      context.go(AppRoutes.home);
    }
  }
}
