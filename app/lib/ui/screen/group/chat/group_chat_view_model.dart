import 'package:data/model/message.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/group_chat_collection.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final groupViewModelChatProvider =
    StateNotifierProvider<GroupChatViewModel, GroupChatState>((ref) {
      final groupChatRepository = ref.watch(groupChatProvider);
      final userRepository = ref.watch(userProvider);
      return GroupChatViewModel(groupChatRepository, userRepository);
    });

class GroupChatViewModel extends StateNotifier<GroupChatState> {
  final GroupChatRepository _groupChatRepository;
  final UserRepository _userRepository;

  GroupChatViewModel(this._groupChatRepository, this._userRepository)
    : super(GroupChatState()) {
    getCurrentUser();
  }

  Future<void> getGroupChat(String groupId) async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _groupChatRepository.getGroupChatMessages(groupId);
      state = state.copyWith(isLoading: false, messageList: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      throw Exception(e);
    }
  }

  Future<void> sendMessage(
    String message,
    String senderId,
    List<String> members,
    String groupId,
  ) async {
    await _groupChatRepository.createGroupChat(
      message,
      senderId,
      members,
      groupId,
    );
    final messages = await _groupChatRepository.getGroupChatMessages(groupId);
    state = state.copyWith(messageList: messages);
  }

  Future<UserAccount> getCurrentUser() async {
    try {
      final currentUser = await _userRepository.getCurrentUser();
      state = state.copyWith(currentUser: currentUser);
      return currentUser;
    } catch (e) {
      throw Exception(e);
    }
  }
}

class GroupChatState {
  final String? groupId;
  final bool isLoading;
  final String? error;
  List<Message>? messageList;
  UserAccount? currentUser;

  GroupChatState({
    this.groupId,
    this.isLoading = false,
    this.error,
    this.messageList,
    this.currentUser,
  });

  GroupChatState copyWith({
    String? groupId,
    bool? isLoading,
    String? error,
    List<Message>? messageList,
    UserAccount? currentUser,
  }) {
    return GroupChatState(
      groupId: groupId ?? this.groupId,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      messageList: messageList ?? this.messageList,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}
