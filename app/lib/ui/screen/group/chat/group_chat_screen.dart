import 'package:app/flow/app_routes.dart';
import 'package:app/ui/screen/group/chat/group_chat_view_model.dart';
import 'package:app/ui/widget/message_send_card.dart';
import 'package:data/model/group.dart';
import 'package:data/repository/group_collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class GroupChatScreen extends ConsumerStatefulWidget {
  const GroupChatScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends ConsumerState<GroupChatScreen> {
  Group? group;
  TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getGroupDetail();
    Future.microtask(() {
      ref.read(groupViewModelChatProvider.notifier).getGroupChat(widget.id);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    getGroupDetail();
  }

  void getGroupDetail() async {
    ref.watch(groupProvider).getGroupDetail(widget.id).then((value) {
      setState(() {
        group = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupChatListState = ref.watch(groupViewModelChatProvider);
    final messageList = groupChatListState.messageList;
    final viewModel = ref.watch(groupViewModelChatProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryBackgroundColor,
        foregroundColor: AppColors.primaryForegroundColor,
        title: InkWell(
          onTap: () {
            context.push(
              '${AppRoutes.groupChat}${AppRoutes.groupDetail}',
              extra: group?.groupId,
            );
          },
          child: Text(
            group?.groupName ?? '',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
        ),
        leadingWidth: 90,
        leading: Row(
          children: [
            IconButton(
              onPressed: () {
                context.pop();
              },
              icon: Icon(Icons.arrow_back),
            ),
            CircleAvatar(
              backgroundColor: Colors.white60,
              backgroundImage:
                  group?.groupImage != null
                      ? NetworkImage(group?.groupImage ?? '')
                      : null,
              child: Icon(Icons.group),
            ),
          ],
        ),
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
                  groupChatListState.isLoading
                      ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      )
                      : groupChatListState.error != null &&
                          messageList?.isEmpty == true
                      ? Center(child: Text(groupChatListState.error!))
                      : messageList?.isEmpty == true
                      ? Container()
                      : ListView.builder(
                        itemCount: messageList?.length,
                        itemBuilder: (context, index) {
                          final message = messageList?[index].message;
                          return Padding(
                            padding:
                                messageList?[index].senderId ==
                                        groupChatListState.currentUser?.id
                                    ? EdgeInsets.only(left: 16.0)
                                    : EdgeInsets.only(right: 16.0),
                            child: Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              color:
                                  messageList?[index].senderId ==
                                          groupChatListState.currentUser?.id
                                      ? AppColors.primaryColor.shade100
                                      : AppColors.primaryColor.shade50,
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
                  viewModel.sendMessage(
                    message,
                    groupChatListState.currentUser!.id!,
                    group!.memberIds!,
                    group!.groupId!,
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
