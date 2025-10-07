import 'package:data/model/group.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/group_collection.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final groupDetailProvider =
    StateNotifierProvider<GroupDetailViewModel, GroupDetailState>((ref) {
      final groupRepository = ref.watch(groupProvider);
      return GroupDetailViewModel(groupRepository);
    });

final groupMemberProvider = FutureProvider.family<UserAccount?, String>((
  ref,
  userId,
) {
  final userRepo = ref.watch(userProvider);
  return userRepo.getUserDetail(userId);
});

class GroupDetailViewModel extends StateNotifier<GroupDetailState> {
  final GroupRepository groupRepository;

  GroupDetailViewModel(this.groupRepository) : super(GroupDetailState());

  Future<void> fetchGroupDetail(String groupId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final group = await groupRepository.getGroupDetail(groupId);
      state = state.copyWith(
        isLoading: false,
        group: group,
        adminId: group!.adminId,
      );
      fetchAdminId(groupId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> fetchAdminId(String groupId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final group = await groupRepository.getGroupDetail(groupId);
      final currentUser = await groupRepository.getCurrentUser();
      state = state.copyWith(
        isLoading: false,
        group: group,
        isAdmin: group!.adminId == currentUser,
        adminId: group.adminId,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> leaveGroup(String groupId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentUser = await getCurrentUser();

      await groupRepository.removeMemberFromGroup(groupId, currentUser!);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<String?> getCurrentUser() async {
    try {
      return await groupRepository.getCurrentUser();
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> deleteGroup(String groupId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await groupRepository.deleteGroup(groupId);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

class GroupDetailState {
  final bool isLoading;
  final String? error;
  final Group? group;
  final String? adminId;
  final bool? isAdmin;

  GroupDetailState({
    this.isLoading = false,
    this.error,
    this.group,
    this.adminId,
    this.isAdmin,
  });

  GroupDetailState copyWith({
    bool? isLoading,
    String? error,
    Group? group,
    String? adminId,
    bool? isAdmin,
  }) {
    return GroupDetailState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      group: group,
      adminId: adminId,
      isAdmin: isAdmin,
    );
  }
}
