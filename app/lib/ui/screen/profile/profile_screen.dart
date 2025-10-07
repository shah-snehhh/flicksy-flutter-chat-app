import 'package:app/flow/app_routes.dart';
import 'package:app/ui/screen/profile/profile_view_model.dart';
import 'package:app/ui/widget/alert_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(profileViewModelProvider);
    return Scaffold(
      backgroundColor: AppColors.primaryForegroundColor,
      body: FutureBuilder(
        future: viewModel.getCurrentUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            );
          } else {
            final user = snapshot.data;
            return ListView(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CircleAvatar(
                          radius: 80,
                          backgroundColor: Colors.grey.shade50,
                          backgroundImage:
                              user!.photoURL?.isNotEmpty == true
                                  ? NetworkImage(user.photoURL ?? '')
                                  : null,
                          child:
                              user.photoURL?.isEmpty == true
                                  ? Icon(Icons.person, size: 80)
                                  : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          user.displayName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),

                      SizedBox(height: 16),

                      appSettingsOption(
                        title: AppText.profile_settings_option_1,
                        icon: Icons.brightness_6,
                      ),

                      appSettingsOption(
                        title: AppText.profile_settings_option_2,
                        icon: Icons.share,
                      ),

                      appSettingsOption(
                        title: AppText.profile_settings_option_3,
                        icon: Icons.logout,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AppAlertDialog(
                                title: AppText.profile_logout_dialog_title,
                                subTitle:
                                    AppText.profile_logout_dialog_subTitle,
                                confirmButtonText:
                                    AppText.profile_logout_dialog_confirm_btn,
                                onConfirm: () {
                                  viewModel.signOut();
                                  context.go(AppRoutes.login);
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget appSettingsOption({
    required String title,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Card(
        color: AppColors.secondaryBackgroundColor.shade300,
        child: ListTile(
          leading: Icon(icon, color: AppColors.primaryIconColor),
          title: Text(
            title,
            style: TextStyle(color: AppColors.primaryTextColor),
          ),
          onTap: onTap,
          trailing: Icon(
            Icons.arrow_forward_ios,
            color: AppColors.primaryIconColor,
          ),
        ),
      ),
    );
  }
}
