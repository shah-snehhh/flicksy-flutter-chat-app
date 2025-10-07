import 'package:cloud_firestore/cloud_firestore.dart';

class Chat {
  final String? id;
  final List<String> participants;
  final String lastMessage;
  final Timestamp timestamp;

  Chat({
    this.id,
    required this.participants,
    required this.lastMessage,
    required this.timestamp,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      participants: List<String>.from(json['participants']),
      lastMessage: json['lastMessage'],
      timestamp: json['timestamp'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'participants': participants,
    'lastMessage': lastMessage,
    'timestamp': timestamp,
  };
}
