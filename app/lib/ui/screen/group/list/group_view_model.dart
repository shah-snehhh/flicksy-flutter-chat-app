import 'package:data/model/group.dart';
import 'package:data/repository/group_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final groupViewModelProvider =
    StateNotifierProvider<GroupViewModel, GroupState>((ref) {
      final groupRepository = ref.watch(groupProvider);
      return GroupViewModel(groupRepository);
    });

class GroupState {
  final bool isLoading;
  final List<Group>? groupList;
  final String? error;

  GroupState({this.isLoading = false, this.groupList, this.error});

  GroupState copyWith({
    bool? isLoading,
    List<Group>? groupList,
    String? error,
  }) {
    return GroupState(
      isLoading: isLoading ?? this.isLoading,
      groupList: groupList ?? this.groupList,
      error: error,
    );
  }
}

class GroupViewModel extends StateNotifier<GroupState> {
  final GroupRepository groupRepository;

  GroupViewModel(this.groupRepository) : super(GroupState()) {
    fetchGroupList();
  }

  Future<void> fetchGroupList() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final groups = await groupRepository.getGroupList();
      state = state.copyWith(isLoading: false, groupList: groups);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
