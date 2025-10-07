import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:data/model/group.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/user.dart';

final groupProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(FirebaseFirestore.instance);
});

class GroupRepository {
  final FirebaseFirestore _firestore;

  GroupRepository(this._firestore);

  CollectionReference<Group> get _groupCollection => _firestore
      .collection('groups')
      .withConverter<Group>(
        fromFirestore: (snapshot, _) => Group.fromJson(snapshot.data()!),
        toFirestore: (group, _) => group.toJson(),
      );

  CollectionReference<UserAccount> get _userCollection => _firestore
      .collection('users')
      .withConverter<UserAccount>(
        fromFirestore: (snapshot, _) => UserAccount.fromJson(snapshot.data()!),
        toFirestore: (user, _) => user.toJson(),
      );

  Future<void> createGroup(
    List<String> memberIds,
    String adminId,
    String groupName,
    String adminName,
  ) async {
    try {
      final group = Group(
        memberIds: memberIds,
        adminId: adminId,
        groupName: groupName,
        lastMessage: '$adminName added you',
        lastMessageTime: Timestamp.now(),
        seenByIds: [],
      );
      final snapshot = await _groupCollection.add(group);
      await snapshot.update({'groupId': snapshot.id});
    } catch (e) {
      throw Exception('XXX Failed to create a group $e');
    }
  }

  Future<List<Group>> getGroupList() async {
    try {
      final currentUserId = await getCurrentUser();

      if (currentUserId == null) {
        return [];
      }

      final snapshot =
          await _groupCollection
              .where('memberIds', arrayContains: currentUserId)
              .get();

      return snapshot.docs.map((e) => e.data()).toList();
    } catch (e) {
      throw Exception('Failed to get group list: $e');
    }
  }

  Future<String?> getCurrentUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final snapshot = await _userCollection.where('uid', isEqualTo: uid).get();
      return snapshot.docs.first.data().id;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<Group?> getGroupDetail(String groupId) async {
    try {
      final group = await _groupCollection.doc(groupId).get();
      if (group.exists) {
        return group.data() as Group;
      }

      return null;
    } catch (e) {
      throw Exception('Failed to get Group $groupId');
    }
  }

  Future<void> deleteGroup(String groupId) async {
    try {
      final group = await getGroupDetail(groupId);
      if (group?.adminId == await getCurrentUser()) {
        final batch = _firestore.batch();
        final groupDoc = _groupCollection.doc(groupId);
        batch.delete(groupDoc);
        final groupMessageCollection = groupDoc.collection('messages');
        final groupMessageSnapshots = await groupMessageCollection.get();
        for (final snapshot in groupMessageSnapshots.docs) {
          batch.delete(snapshot.reference);
        }
        await batch.commit();
      } else {
        throw Exception('You can\'t delete this group');
      }
    } catch (e) {
      throw Exception('Failed to delete group: $e');
    }
  }

  Future<void> removeMemberFromGroup(String groupId, String memberId) async {
    try {
      final group = await getGroupDetail(groupId);
      if (group?.adminId != await getCurrentUser()) {
        final newMemberIds = List<String>.from(group!.memberIds!)
          ..remove(memberId);
        await _groupCollection.doc(groupId).update({'memberIds': newMemberIds});
      } else {
        throw Exception('You can\'t remove member from this group');
      }
    } catch (e) {
      throw Exception('Failed to remove member from group: $e');
    }
  }
}
