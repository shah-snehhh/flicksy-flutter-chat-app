import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data/model/message.dart';
import 'package:data/model/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final groupChatProvider = Provider<GroupChatRepository>((ref) {
  return GroupChatRepository(FirebaseFirestore.instance);
});

class GroupChatRepository {
  final FirebaseFirestore _firestore;

  GroupChatRepository(this._firestore);

  CollectionReference<UserAccount> get userCollection => _firestore
      .collection('users')
      .withConverter<UserAccount>(
        fromFirestore: (snapshot, _) => UserAccount.fromJson(snapshot.data()!),
        toFirestore: (user, _) => user.toJson(),
      );

  Future<UserAccount> getCurrentUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final snapshot = await userCollection.where('uid', isEqualTo: uid).get();
      return snapshot.docs.first.data();
    } catch (e) {
      throw Exception(e);
    }
  }

  CollectionReference<Message> groupMessageCollection(String groupId) =>
      _firestore
          .collection('groups/$groupId/messages')
          .withConverter<Message>(
            fromFirestore: (snapshot, _) => Message.fromJson(snapshot.data()!),
            toFirestore: (message, _) => message.toJson(),
          );

  Future<void> createGroupChat(
    String lastMessage,
    String senderId,
    List<String> receiverIds,
    String groupId,
  ) async {
    try {
      final getGroup = await _firestore.collection('groups').doc(groupId).get();

      final doc = await groupMessageCollection(groupId).add(
        Message(
          senderId: senderId,
          receiverId: receiverIds,
          message: [lastMessage],
          timestamp: Timestamp.now(),
          isSent: true,
          isSeen: false,
        ),
      );

      await getGroup.reference.update({
        'lastMessage': lastMessage,
        'lastMessageTime': Timestamp.now(),
        'seenByIds': [],
      });

      await doc.update({'id': doc.id});
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Message>> getGroupChatMessages(String? groupId) async {
    try {
      if (groupId == null) {
        print('Invalid group Id');
        return [];
      }

      final messages =
          await groupMessageCollection(groupId).orderBy('timestamp').get();
      return messages.docs.map((e) => e.data()).toList();
    } catch (e) {
      throw Exception('Failed to get messages: $e');
    }
  }
}
