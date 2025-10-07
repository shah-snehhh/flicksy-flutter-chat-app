import 'package:app/ui/screen/group/list/group_view_model.dart';
import 'package:app/ui/widget/text_input_field.dart';
import 'package:app/ui/widget/user_list_tile.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

import 'create_group_view_model.dart';

class GroupCreateScreen extends ConsumerStatefulWidget {
  const GroupCreateScreen({super.key, required this.users});

  final List<UserAccount> users;

  @override
  ConsumerState<GroupCreateScreen> createState() => _GroupCreateScreenState();
}

class _GroupCreateScreenState extends ConsumerState<GroupCreateScreen> {
  final groupNameController = TextEditingController();
  List<String> selectedUserIds = [];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(groupCreateViewModelProvider);
    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      appBar: AppBar(
        title: Text(AppText.create_group_title),
        backgroundColor: AppColors.secondaryBackgroundColor,
        foregroundColor: AppColors.primaryForegroundColor,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    radius: 80,
                    backgroundColor: AppColors.primaryDisabledColor.shade100,
                    child: const Icon(Icons.photo_rounded, size: 120),
                  ),
                ),
                TextInputField(
                  controller: groupNameController,
                  hint: AppText.create_group_text_input_hint,
                  type: TextInputType.text,
                ),
                const Divider(color: AppColors.primaryDisabledColor),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    AppText.add_member_title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: widget.users.length,
                  itemBuilder: (context, index) {
                    final user = widget.users[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: UserListTile(
                        backgroundImage:
                            user.photoURL?.isNotEmpty == true
                                ? NetworkImage(user.photoURL ?? '')
                                : null,
                        title: user.displayName,
                        subtitle: user.email,
                        trailing: Checkbox(
                          activeColor: AppColors.primaryColor,
                          checkColor: Colors.white,
                          value: selectedUserIds.contains(user.id),
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                selectedUserIds.add(user.id!);
                              } else {
                                selectedUserIds.remove(user.id);
                              }
                            });
                          },
                        ),
                        child:
                            user.photoURL?.isEmpty == true
                                ? Icon(Icons.person)
                                : null,
                        onTap: () {
                          setState(() {
                            if (selectedUserIds.contains(user.id)) {
                              selectedUserIds.remove(user.id);
                            } else {
                              selectedUserIds.add(user.id!);
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryBackgroundColor,
                      foregroundColor: AppColors.primaryForegroundColor,
                    ),
                    onPressed: state.isLoading ? null : createGroup,
                    child:
                        state.isLoading
                            ? const CircularProgressIndicator()
                            : Text(AppText.create_group_title),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void createGroup() async {
    if (groupNameController.text.isEmpty) {
      _showSnackbar(AppText.empty_group_name_message);
      return;
    } else if (selectedUserIds.isEmpty) {
      _showSnackbar(AppText.empty_group_members);
      return;
    } else if (selectedUserIds.length < 2) {
      _showSnackbar(AppText.add_more_group_members);
      return;
    }

    final admin = await ref.read(userProvider).getCurrentUser();
    selectedUserIds.add(admin.id!);

    await ref
        .read(groupCreateViewModelProvider.notifier)
        .createGroup(
          selectedUserIds,
          admin.id!,
          groupNameController.text,
          admin.displayName,
        );

    if (mounted) {
      _showSnackbar(AppText.group_create_message);
      ref.read(groupViewModelProvider.notifier).fetchGroupList();
      context.pop();
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
