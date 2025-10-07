import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data/model/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final userProvider = Provider<UserRepository>((ref) {
  return UserRepository(FirebaseFirestore.instance);
});

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository(this._firestore);

  CollectionReference<UserAccount> get userCollection => _firestore
      .collection('users')
      .withConverter<UserAccount>(
        fromFirestore: (snapshot, _) => UserAccount.fromJson(snapshot.data()!),
        toFirestore: (user, _) => user.toJson(),
      );

  Future<void> createUser({
    required String email,
    required String displayName,
    String? phoneNo,
    String? imageUrl,
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      final user = UserAccount(
        uid: uid,
        email: email,
        displayName: displayName,
        phoneNumber: phoneNo ?? '',
        photoURL: imageUrl ?? '',
      );
      final snapshot = await userCollection.add(user);
      await snapshot.update({'id': snapshot.id});
    } catch (e) {
      print('ADD EXCEPTION :- $e');
      throw Exception(e);
    }
  }

  Future<List<UserAccount>> getUserList() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final snapshot =
          await userCollection.where('uid', isNotEqualTo: uid).get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<UserAccount> getCurrentUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final snapshot = await userCollection.where('uid', isEqualTo: uid).get();
      return snapshot.docs.first.data();
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<bool> isUserExist(String email) async {
    try {
      final snapshot =
          await userCollection.where('email', isEqualTo: email).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      throw Exception('Error signing out: $e');
    }
  }

  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        print('No user found for that email.');
        return false;
      } else if (e.code == 'wrong-password') {
        print('Wrong password provided for that user.');
        return false;
      }
      return false;
    }
  }

  Future<UserAccount?> getUserDetail(String userId) async {
    try {
      final user = await userCollection.doc(userId).get();
      return user.data();
    } catch (e) {
      throw Exception('Failed to get user\'s detail id $userId');
    }
  }
}
