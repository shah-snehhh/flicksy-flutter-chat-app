import 'package:app/ui/screen/home/chat/user_chat_view_model.dart';
import 'package:app/ui/widget/message_send_card.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class UserChatScreen extends ConsumerStatefulWidget {
  const UserChatScreen({super.key, required this.userId, this.chatId});

  final String userId;
  final String? chatId;

  @override
  ConsumerState<UserChatScreen> createState() => _UserChatScreenState();
}

class _UserChatScreenState extends ConsumerState<UserChatScreen> {
  UserAccount? user;
  TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final chatViewModel = ref.read(userChatListProvider.notifier);
      chatViewModel.resetState();

      if (widget.chatId != null && widget.chatId!.isNotEmpty) {
        chatViewModel.fetchUserChatList(widget.chatId!);
      } else {
        ref.watch(userChatListProvider.notifier).getUserChat(widget.userId);
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    getUserDetail();
  }

  void getUserDetail() {
    ref.watch(userProvider).getUserDetail(widget.userId).then((value) {
      setState(() {
        user = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final userChatListState = ref.watch(userChatListProvider);
    final messageList = userChatListState.messageList;
    final chatViewModel = ref.watch(userChatListProvider.notifier);
    return Scaffold(
      backgroundColor: AppColors.primaryForegroundColor,
      appBar: AppBar(
        foregroundColor: AppColors.primaryForegroundColor,
        backgroundColor: AppColors.primaryColor,
        leadingWidth: 90,
        leading: Row(
          children: [
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
            ),
            CircleAvatar(
              radius: 20,
              backgroundImage:
                  user?.photoURL?.isNotEmpty == true ? NetworkImage(user?.photoURL ?? '') : null,
              child: user?.photoURL?.isEmpty == true ? const Icon(Icons.person) : null,
            ),
          ],
        ),
        title: Text(user?.displayName ?? 'User'),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: Image.asset(AppText.app_background).image,
            fit: BoxFit.cover,
            opacity: 0.5,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child:
                  userChatListState.isLoading
                      ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      )
                      : userChatListState.error != null &&
                          widget.chatId?.isNotEmpty == true
                      ? Center(child: Text(userChatListState.error!))
                      : messageList?.isEmpty == true &&
                          widget.chatId?.isEmpty == true
                      ? Container()
                      : ListView.builder(
                        itemCount: messageList?.length ?? 0,
                        itemBuilder: (context, index) {
                          final message = messageList?[index].message;
                          return Padding(
                            padding:
                                userChatListState.currentUser?.id ==
                                        messageList?[index].senderId
                                    ? const EdgeInsets.only(left: 16.0)
                                    : const EdgeInsets.only(right: 16.0),
                            child: Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              color:
                                  userChatListState.currentUser?.id ==
                                          messageList?[index].senderId
                                      ? AppColors.primaryColor.shade50
                                      : AppColors.primaryColor.shade100,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  message?.first ?? '',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
            ),
            SendMessageCard(
              controller: messageController,
              send: () async {
                String message = messageController.text;
                if (message.isNotEmpty) {
                  final currentUser =
                      await ref.watch(userProvider).getCurrentUser();

                  chatViewModel.sendMessage(
                    message,
                    userChatListState.chatId,
                    currentUser.id!,
                    widget.userId,
                  );
                }
                messageController.clear();
              },
            ),
          ],
        ),
      ),
    );
  }
}
