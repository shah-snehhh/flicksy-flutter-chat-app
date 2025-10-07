import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data/model/chat.dart';
import 'package:data/model/message.dart';
import 'package:data/model/user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(FirebaseFirestore.instance);
});

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository(this._firestore);

  CollectionReference<Chat> chatCollection() => _firestore
      .collection('chats')
      .withConverter<Chat>(
        fromFirestore: (snapshot, _) => Chat.fromJson(snapshot.data()!),
        toFirestore: (chat, _) => chat.toJson(),
      );

  CollectionReference<Message> messageCollection(String chatId) => _firestore
      .collection('chats/$chatId/messages')
      .withConverter<Message>(
        fromFirestore: (snapshot, _) => Message.fromJson(snapshot.data()!),
        toFirestore: (message, _) => message.toJson(),
      );

  Future<String> createChat({
    required String lastMessage,
    required String senderId,
    required String receiverId,
  }) async {
    try {
      final chatQuery = chatCollection().where(
        'participants',
        whereIn: [
          [senderId, receiverId],
          [receiverId, senderId],
        ],
      );

      final chats = await chatQuery.get();

      if (chats.docs.isNotEmpty) {
        final chat = chats.docs.first;
        final doc = await messageCollection(chat.id).add(
          Message(
            senderId: senderId,
            receiverId: [receiverId],
            message: [lastMessage],
            timestamp: Timestamp.now(),
            isSent: true,
            isSeen: false,
          ),
        );
        await doc.update({'id': doc.id});
        await chat.reference.update({
          'lastMessage': lastMessage,
          'timestamp': DateTime.now(),
        });
        return chat.id;
      } else {
        final chat = Chat(
          participants: [receiverId, senderId],
          lastMessage: lastMessage,
          timestamp: Timestamp.now(),
        );

        final snapshot = await chatCollection().add(chat);
        await snapshot.update({'id': snapshot.id});

        final doc = await messageCollection(snapshot.id).add(
          Message(
            senderId: senderId,
            receiverId: [receiverId],
            message: [lastMessage],
            timestamp: Timestamp.now(),
            isSent: true,
            isSeen: false,
          ),
        );
        await doc.update({'id': doc.id});
        return snapshot.id;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<String?> isChatExist(String user1, String user2) async {
    try {
      final doc =
          await chatCollection()
              .where(
                'participants',
                whereIn: [
                  [user1, user2],
                  [user2, user1],
                ],
              )
              .get();

      if (doc.docs.isNotEmpty) {
        return doc.docs.first.reference.id;
      }
    } catch (e) {
      throw Exception(e);
    }
    return null;
  }

  Stream<List<Chat>> getUserChatCollectionStream(String userId) {
    return chatCollection()
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data().participants.length < 3)
          .map((doc) => doc.data())
          .toList();
    });
  }

  Future<List<Message>> getUserChatMessages(String chatId) async {
    try {
      final snapshot = await messageCollection(chatId)
          .orderBy('timestamp')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('Failed to get messages: $e');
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
}
