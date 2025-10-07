import 'package:app/flow/app_routes.dart';
import 'package:app/ui/screen/home/users/user_list_view_model.dart';
import 'package:app/ui/widget/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(userListProvider.notifier).fetchUserList());
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(userListProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(true),
        ),
        title: Text(AppText.user_list_screen_app_title),
        backgroundColor: AppColors.secondaryBackgroundColor,
        foregroundColor: Colors.white,
      ),
      body:
          viewModel.isLoading
              ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              )
              : viewModel.error?.isNotEmpty == true
              ? Center(child: Text(viewModel.error!))
              : (viewModel.usersList?.isEmpty ?? true)
              ? const Center(child: Text(AppText.user_list_screen_empty_list))
              : RefreshIndicator(
                color: AppColors.primaryColor,
                backgroundColor: AppColors.primaryForegroundColor,
                onRefresh:
                    () => ref.read(userListProvider.notifier).fetchUserList(),
                child: ListView(
                  children: [
                    ListTile(
                      tileColor: Colors.grey.shade50,
                      shape: Border(
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                      onTap: () {
                        context.push(
                          '${AppRoutes.userList}${AppRoutes.groupCreate}',
                          extra: viewModel.usersList,
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.shade200,
                        child: Icon(Icons.group_add),
                      ),
                      title: Text(
                        AppText.user_list_screen_group_create,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: viewModel.usersList?.length,
                      itemBuilder: (context, index) {
                        final user = viewModel.usersList?[index];
                        return UserListTile(
                          backgroundImage: NetworkImage(user?.photoURL ?? ''),
                          title: user?.displayName ?? '',
                          subtitle: user?.email ?? '',
                          child:
                              user?.photoURL?.isEmpty == true
                                  ? const Icon(Icons.person)
                                  : null,
                          onTap: () {
                            context.push(
                              AppRoutes.chat,
                              extra: {'userId': user?.id, 'chatId': ''},
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
    );
  }
}
