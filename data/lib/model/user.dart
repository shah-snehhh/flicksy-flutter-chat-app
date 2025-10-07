class UserAccount {
  final String? uid;
  final String? id;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? phoneNumber;

  UserAccount({
    this.id,
    this.uid,
    required this.email,
    required this.displayName,
    this.photoURL = '',
    this.phoneNumber = '',
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'],
      email: json['email'],
      displayName: json['displayName'],
      photoURL: json['photoURL'],
      phoneNumber: json['phoneNumber'],
      uid: json['uid'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoURL': photoURL,
    'phoneNumber': phoneNumber,
  };
}
