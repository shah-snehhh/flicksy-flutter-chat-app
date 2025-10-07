import 'package:data/model/user.dart';
import 'package:data/repository/user_chat_collection.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userListProvider =
    StateNotifierProvider<UserListViewModel, UserListState>((ref) {
      final userRepository = ref.watch(userProvider);
      final chatRepository = ref.watch(chatProvider);
      return UserListViewModel(userRepository, chatRepository);
    });

class UserListViewModel extends StateNotifier<UserListState> {
  final UserRepository userRepository;
  final ChatRepository chatRepository;

  UserListViewModel(this.userRepository, this.chatRepository)
    : super(UserListState()) {
    fetchUserList();
  }

  Future<void> fetchUserList() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final users = await userRepository.getUserList();
      state = state.copyWith(isLoading: false, usersList: users);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

class UserListState {
  final bool isLoading;
  final List<UserAccount>? usersList;
  final String? error;

  UserListState({this.isLoading = false, this.usersList, this.error});

  UserListState copyWith({
    bool? isLoading,
    List<UserAccount>? usersList,
    String? error,
  }) {
    return UserListState(
      isLoading: isLoading ?? this.isLoading,
      usersList: usersList ?? this.usersList,
      error: error,
    );
  }
}
