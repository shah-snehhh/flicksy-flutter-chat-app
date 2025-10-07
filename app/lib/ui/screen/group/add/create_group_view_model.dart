import 'package:data/repository/group_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupCreateState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  GroupCreateState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  GroupCreateState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return GroupCreateState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class GroupCreateViewModel extends StateNotifier<GroupCreateState> {
  final GroupRepository groupRepository;

  GroupCreateViewModel(this.groupRepository) : super(GroupCreateState());

  Future<void> createGroup(
      List<String> memberIds,
      String adminId,
      String groupName,
      String adminName,
      ) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await groupRepository.createGroup(
        memberIds,
        adminId,
        groupName,
        adminName,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Group created successfully!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create group: $e',
      );
    }
  }
}

final groupCreateViewModelProvider =
StateNotifierProvider<GroupCreateViewModel, GroupCreateState>((ref) {
  final groupRepository = ref.watch(groupProvider);
  return GroupCreateViewModel(groupRepository);
});