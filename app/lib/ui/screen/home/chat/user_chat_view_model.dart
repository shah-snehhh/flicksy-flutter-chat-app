import 'package:data/model/message.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/user_chat_collection.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userChatListProvider =
StateNotifierProvider<UserChatListViewModel, UserChatListState>((ref) {
  final chatRepository = ref.watch(chatProvider);
  final userRepository = ref.watch(userProvider);
  return UserChatListViewModel(chatRepository, userRepository);
});

class UserChatListViewModel extends StateNotifier<UserChatListState> {
  UserChatListViewModel(this.chatRepository, this.userRepository)
      : super(const UserChatListState());

  final ChatRepository chatRepository;
  final UserRepository userRepository;

  Future<void> fetchUserChatList(String chatId) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await chatRepository.getCurrentUser();
      final messages = await chatRepository.getUserChatMessages(chatId);

      if (messages.isEmpty) {
        state = state.copyWith(isLoading: false);
        return;
      }

      state = state.copyWith(
        isLoading: false,
        chatId: chatId,
        currentUser: user,
        messageList: messages,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendMessage(
      String message,
      String? chatId,
      String senderId,
      String receiverId,
      ) async {
    try {
      final newChatId = await chatRepository.createChat(
        lastMessage: message,
        senderId: senderId,
        receiverId: receiverId,
      );

      final messages = await chatRepository.getUserChatMessages(newChatId);

      if (messages.isEmpty) {
        return;
      }

      state = state.copyWith(
        chatId: newChatId,
        messageList: messages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to send message :- $e',
      );
      throw Exception(e);
    }
  }

  Future<void> getUserChat(String userId) async {
    try {
      final currentUser = await chatRepository.getCurrentUser();
      final chat = await chatRepository.isChatExist(userId, currentUser.id!);

      if (chat == null) {
        state = state.copyWith(isLoading: false, messageList: []);
        return;
      }

      return await fetchUserChatList(chat);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        messageList: [],
      );
    }
  }

  Future<UserAccount?> getCurrentUser(String id) async {
    try {
      final user = await userRepository.getUserDetail(id);
      state = state.copyWith(anotherUser: user);
      return user;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get user :- $e',
      );
      throw Exception(e);
    }
  }

  void resetState() {
    state = const UserChatListState();
  }
}

class UserChatListState {
  final bool isLoading;
  final String? error;
  final String? chatId;
  final UserAccount? currentUser;
  final UserAccount? anotherUser;
  final List<Message>? messageList;

  const UserChatListState({
    this.isLoading = false,
    this.error,
    this.chatId,
    this.currentUser,
    this.anotherUser,
    this.messageList,
  });

  UserChatListState copyWith({
    bool? isLoading,
    String? error,
    String? chatId,
    UserAccount? currentUser,
    UserAccount? anotherUser,
    List<Message>? messageList,
  }) {
    return UserChatListState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      chatId: chatId ?? this.chatId,
      anotherUser: anotherUser ?? this.anotherUser,
      currentUser: currentUser ?? this.currentUser,
      messageList: messageList ?? this.messageList,
    );
  }
}
