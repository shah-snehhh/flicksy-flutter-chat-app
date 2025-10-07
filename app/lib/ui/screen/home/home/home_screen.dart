import 'package:app/flow/app_routes.dart';
import 'package:app/ui/widget/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';

import 'home_view_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final notifier = ref.read(homeViewModelProvider.notifier);

    final chatList = state.chatList ?? [];

    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryForegroundColor,
        title: Text(
          'Chats',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.primaryColor),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          if (state.error != null) {
            return Center(child: Text("Error: ${state.error}"));
          }

          if (chatList.isEmpty) {
            return const Center(child: Text("Start a conversation"));
          }

          return RefreshIndicator(
            color: AppColors.primaryColor,
            backgroundColor: AppColors.primaryBackgroundColor,
            onRefresh: () async {
              await notifier.refresh();
            },
            child: ListView.builder(
              itemCount: chatList.length,
              itemBuilder: (context, index) {
                final chat = chatList[index];
                final anotherUserId = chat.participants.firstWhere(
                  (id) => id != state.currentUser?.id,
                  orElse: () => '',
                );

                return ref
                    .watch(userDetailsProvider(anotherUserId))
                    .when(
                      data: (user) {
                        return user == null
                            ? const ListTile(title: Text("User not found"))
                            : UserListTile(
                              backgroundImage:
                                  user.photoURL?.isNotEmpty == true
                                      ? NetworkImage(user.photoURL!)
                                      : null,
                              title: user.displayName,
                              subtitle: chat.lastMessage,
                              child:
                                  user.photoURL?.isEmpty == true
                                      ? const Icon(Icons.person)
                                      : null,
                              onTap: () {
                                context.push(
                                  AppRoutes.chat,
                                  extra: {'userId': user.id, 'chatId': chat.id},
                                );
                              },
                            );
                      },
                      loading: () {
                        return Card(
                          color: AppColors.secondaryBackgroundColor.shade300,
                        );
                      },
                      error: (e, _) => ListTile(title: Text('Error: $e')),
                    );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.userList),
        foregroundColor: Colors.white,
        backgroundColor: AppColors.secondaryBackgroundColor,
        child: const Icon(Icons.edit),
      ),
    );
  }
}
