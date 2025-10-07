import 'package:data/repository/user_collection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpState {
  final bool isLoading;
  final String? error;

  SignUpState({this.isLoading = false, this.error});

  SignUpState copyWith({bool? isLoading, String? error}) {
    return SignUpState(isLoading: isLoading ?? this.isLoading, error: error);
  }
}

class SignUpViewModel extends StateNotifier<SignUpState> {
  final UserRepository userRepository;

  SignUpViewModel(this.userRepository) : super(SignUpState());

  Future<bool> signUp({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = 'The password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'The email is already registered.';
      } else {
        errorMessage = e.message ?? 'Something went wrong.';
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Unexpected error occurred.',
      );
      return false;
    }
  }

  Future<void> createUserAccount(
    String email,
    String name,
    String phone,
  ) async {
    try {
      await userRepository.createUser(
        email: email,
        displayName: name,
        phoneNo: phone,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error creating account : $e',
      );
    }
  }

  bool isPasswordValid(String password) {
    if (password.length < 6) return false;
    final hasSpecialOrDigit = RegExp(r'[0-9!@#\$&*~]').hasMatch(password);
    return hasSpecialOrDigit;
  }
}

final signUpProvider = StateNotifierProvider<SignUpViewModel, SignUpState>((
  ref,
) {
  final userRepository = ref.watch(userProvider);
  return SignUpViewModel(userRepository);
});
