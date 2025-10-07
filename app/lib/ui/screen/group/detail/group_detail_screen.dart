import 'package:app/flow/app_routes.dart';
import 'package:app/ui/screen/group/detail/group_detail_view_model.dart';
import 'package:app/ui/widget/alert_dialog.dart';
import 'package:app/ui/widget/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  String? currentUser;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(groupDetailProvider.notifier).fetchGroupDetail(widget.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(groupDetailProvider);
    final group = state.group;
    final viewModel = ref.watch(groupDetailProvider.notifier);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(AppText.group_detail_title),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.primaryForegroundColor,
      ),
      body:
          state.isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.blue))
              : state.error != null
              ? Center(child: Text(state.error!))
              : state.group == null
              ? Center(child: Text('No Group Available'))
              : Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CircleAvatar(
                            radius: 80,
                            backgroundColor: Colors.grey.shade100,
                            backgroundImage:
                                group?.groupImage?.isNotEmpty == true
                                    ? NetworkImage(group?.groupImage ?? '')
                                    : null,
                            child:
                                group?.groupImage?.isEmpty == true
                                    ? Icon(Icons.photo_rounded, size: 120)
                                    : null,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              Text(
                                group?.groupName ?? '',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        const Divider(color: Colors.grey),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Group Members',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: group?.memberIds?.length,
                          itemBuilder: (context, index) {
                            return FutureBuilder(
                              future: ref.watch(
                                groupMemberProvider(
                                  group!.memberIds![index],
                                ).future,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Card(
                                    color: AppColors.secondaryBackgroundColor,
                                  );
                                } else if (snapshot.hasData) {
                                  final user = snapshot.data!;
                                  final isAdmin = group.adminId == user.id;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4.0,
                                    ),
                                    child: UserListTile(
                                      backgroundImage:
                                          user.photoURL?.isNotEmpty == true
                                              ? NetworkImage(
                                                user.photoURL ?? '',
                                              )
                                              : null,
                                      title:
                                          '${user.displayName} ${isAdmin ? '(Admin)' : ''}',
                                      subtitle: user.email,
                                      child:
                                          user.photoURL?.isEmpty == true
                                              ? const Icon(Icons.person)
                                              : null,
                                      onTap: () {},
                                    ),
                                  );
                                } else {
                                  return const SizedBox.shrink();
                                }
                              },
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.secondaryBackgroundColor,
                                    foregroundColor:
                                        AppColors.primaryForegroundColor,
                                  ),
                                  child: Text(
                                    state.isAdmin == true
                                        ? 'Delete Group'
                                        : 'Leave Group',
                                  ),
                                  onPressed: () async {
                                    if (state.isAdmin == true) {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AppAlertDialog(
                                            title: 'Delete Group',
                                            subTitle:
                                                'Are you sure you want to delete this group?',
                                            confirmButtonText: 'Delete',
                                            onConfirm: () async {
                                              viewModel.deleteGroup(
                                                group!.groupId!,
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Group Deleted',
                                                  ),
                                                ),
                                              );
                                              context.go(AppRoutes.home);
                                            },
                                          );
                                        },
                                      );
                                    } else {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AppAlertDialog(
                                            title: 'Leave Group',
                                            subTitle:
                                                'Are you sure you want to leave this group?',
                                            confirmButtonText: 'Leave',
                                            onConfirm: () async {
                                              viewModel.leaveGroup(
                                                group!.groupId!,
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Group Exited'),
                                                ),
                                              );
                                              context.go(AppRoutes.home);
                                            },
                                          );
                                        },
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
