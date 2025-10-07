import 'package:cloud_firestore/cloud_firestore.dart';

class Group {
  final String? groupId;
  final String groupName;
  final String? groupImage;
  final List<String>? memberIds;
  final String? adminId;
  final String? lastMessage;
  final List<String>? seenByIds;
  final Timestamp? lastMessageTime;

  Group({
    this.groupId,
    required this.groupName,
    this.groupImage = '',
    required this.memberIds,
    required this.adminId,
    this.lastMessage = '',
    this.seenByIds ,
    this.lastMessageTime,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      groupId: json['groupId'],
      groupName: json['groupName'],
      memberIds: List<String>.from(json['memberIds']),
      adminId: json['adminId'],
      groupImage: json['groupImage'],
      lastMessage: json['lastMessage'],
      seenByIds: List<String>.from(json['seenByIds']),
      lastMessageTime: json['lastMessageTime'],
    );
  }

  Map<String, dynamic> toJson() => {
    'groupId': groupId,
    'groupName': groupName,
    'memberIds': memberIds,
    'adminId': adminId,
    'groupImage': groupImage,
    'lastMessage': lastMessage,
    'seenByIds': seenByIds,
    'lastMessageTime': lastMessageTime,
  };
}
