import 'package:app/flow/app_routes.dart';
import 'package:app/ui/widget/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';

import 'group_view_model.dart';

class GroupScreen extends ConsumerStatefulWidget {
  const GroupScreen({super.key});

  @override
  ConsumerState<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends ConsumerState<GroupScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(groupViewModelProvider.notifier).fetchGroupList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(groupViewModelProvider);
    final viewModel = ref.watch(groupViewModelProvider.notifier);
    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Groups',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.primaryColor),
        ),
        backgroundColor: Colors.white,
      ),
      body:
          state.isLoading
              ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              )
              : state.error?.isNotEmpty == true
              ? Center(child: Text(state.error!))
              : (state.groupList?.isEmpty ?? true)
              ? const Center(child: Text('Create a group'))
              : RefreshIndicator(
                color: AppColors.primaryColor,
                backgroundColor: AppColors.primaryForegroundColor,
                onRefresh: () async => viewModel.fetchGroupList(),
                child: ListView.builder(
                  itemCount: state.groupList!.length,
                  itemBuilder: (context, index) {
                    final group = state.groupList![index];
                    return UserListTile(
                      title: group.groupName,
                      subtitle: group.lastMessage ?? '',
                      onTap:
                          () => context.push(
                            AppRoutes.groupChat,
                            extra: group.groupId,
                          ),
                      backgroundImage:
                          group.groupImage!.isNotEmpty
                              ? NetworkImage(group.groupImage!)
                              : null,
                      child:
                          group.groupImage!.isEmpty
                              ? const Icon(
                                Icons.group,
                                color: AppColors.primaryColor,
                              )
                              : null,
                    );
                  },
                ),
              ),
    );
  }
}
