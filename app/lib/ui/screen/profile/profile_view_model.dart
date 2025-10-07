import 'package:data/model/user.dart';
import 'package:data/repository/user_collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileViewModel extends ChangeNotifier {
  final UserRepository _userCollection;

  ProfileViewModel(this._userCollection);

  Future<UserAccount> getCurrentUser() async {
    return await _userCollection.getCurrentUser();
  }

  void signOut() {
    _userCollection.signOut();
  }
}

final profileViewModelProvider = ChangeNotifierProvider<ProfileViewModel>((
  ref,
) {
  return ProfileViewModel(ref.watch(userProvider));
});
