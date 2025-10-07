import 'dart:async';

import 'package:data/model/chat.dart';
import 'package:data/model/user.dart';
import 'package:data/repository/user_chat_collection.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeViewModelProvider =
StateNotifierProvider<HomeViewModel, HomeState>((ref) {
  final chatRepo = ref.watch(chatProvider);
  final userRepo = ref.watch(userProvider);

  return HomeViewModel(chatRepo, userRepo);
});

final userDetailsProvider =
FutureProvider.family<UserAccount?, String>((ref, userId) {
  final userRepo = ref.watch(userProvider);
  return userRepo.getUserDetail(userId);
});

class HomeState {
  final bool isLoading;
  final UserAccount? currentUser;
  final List<Chat>? chatList;
  final String? error;

  HomeState({
    this.isLoading = false,
    this.currentUser,
    this.chatList,
    this.error,
  });

  HomeState copyWith({
    bool? isLoading,
    UserAccount? currentUser,
    List<Chat>? chatList,
    String? error,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      currentUser: currentUser ?? this.currentUser,
      chatList: chatList ?? this.chatList,
      error: error,
    );
  }
}

class HomeViewModel extends StateNotifier<HomeState> {
  final ChatRepository chatRepository;
  final UserRepository userRepository;

  StreamSubscription<List<Chat>>? _chatStreamSub;

  HomeViewModel(this.chatRepository, this.userRepository)
      : super(HomeState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await userRepository.getCurrentUser();
      state = state.copyWith(currentUser: user, isLoading: false);

      _listenToChatList(user.id!);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _listenToChatList(String userId) {
    _chatStreamSub?.cancel();
    _chatStreamSub =
        chatRepository.getUserChatCollectionStream(userId).listen((chatList) {
          state = state.copyWith(chatList: chatList);
        });
  }

  Future<void> refresh() async {
    await _init();
  }

  @override
  void dispose() {
    _chatStreamSub?.cancel();
    super.dispose();
  }
}
