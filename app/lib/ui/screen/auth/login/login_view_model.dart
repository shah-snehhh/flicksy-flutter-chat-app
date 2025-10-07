import 'package:data/repository/user_collection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final loginViewModelProvider =
    StateNotifierProvider<LoginViewModel, LoginState>((ref) {
      final auth = FirebaseAuth.instance;
      final userRepo = ref.watch(userProvider);
      return LoginViewModel(auth, userRepo);
    });

class LoginViewModel extends StateNotifier<LoginState> {
  final FirebaseAuth _auth;
  final UserRepository _userRepository;

  LoginViewModel(this._auth, this._userRepository) : super(const LoginState());

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
    required Function onSuccess,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final exists = await _userRepository.isUserExist(email);
      if (!exists) {
        state = state.copyWith(errorMessage: 'User does not exist');
        return;
      }

      final signInResult = await _userRepository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!signInResult) {
        state = state.copyWith(errorMessage: 'Sign-In failed');
        return;
      }

      onSuccess();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        state = state.copyWith(errorMessage: 'Incorrect password');
      } else {
        state = state.copyWith(errorMessage: 'Sign-In failed: ${e.message}');
      }
    } catch (e) {
      state = state.copyWith(errorMessage: 'Sign-In failed: ${e.toString()}');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> signInWithGoogle(Function onSuccess) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      final result = await _auth.signInWithCredential(credential);
      final user = result.user;

      if (user != null) {
        final exists = await _userRepository.isUserExist(user.email!);
        if (!exists) {
          await _userRepository.createUser(
            email: user.email!,
            displayName: user.displayName ?? '',
            imageUrl: user.photoURL ?? '',
          );
        }
        onSuccess();
      }
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Google Sign-In failed: ${e.toString()}',
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

class LoginState {
  final bool isLoading;
  final String? errorMessage;

  const LoginState({this.isLoading = false, this.errorMessage});

  LoginState copyWith({bool? isLoading, String? errorMessage}) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
