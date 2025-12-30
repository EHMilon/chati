/// User model for chat participants
class User {
  final String id;
  final String username;
  final String? avatarUrl;
  final DateTime? lastSeen;
  final bool isOnline;

  User({
    required this.id,
    required this.username,
    this.avatarUrl,
    this.lastSeen,
    this.isOnline = false,
  });

  /// Create user from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      avatarUrl: json['avatarUrl'],
      lastSeen: json['lastSeen'] != null 
          ? DateTime.parse(json['lastSeen'])
          : null,
      isOnline: json['isOnline'] ?? false,
    );
  }

  /// Convert user to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'avatarUrl': avatarUrl,
      'lastSeen': lastSeen?.toIso8601String(),
      'isOnline': isOnline,
    };
  }

  /// Create a new user instance
  factory User.create({required String username, String? avatarUrl}) {
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      avatarUrl: avatarUrl,
      isOnline: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User{id: $id, username: $username, isOnline: $isOnline}';
  }
}
