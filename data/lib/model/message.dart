import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  String? id;
  String senderId;
  List<String> receiverId;
  List<String> message;
  final Timestamp timestamp;
  bool isSent;
  bool? isSeen;

  Message({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    required this.isSent,
    this.isSeen = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: List<String>.from(json['receiverId']),
      message: List<String>.from(json['message']),
      timestamp: json['timestamp'],
      isSent: json['isSent'],
      isSeen: json['isSeen'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'receiverId': receiverId,
    'message': message,
    'timestamp': timestamp,
    'isSent': isSent,
    'isSeen': isSeen,
  };
}