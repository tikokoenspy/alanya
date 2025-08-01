class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImage;
  final UserStatus status;
  final DateTime lastSeen;
  final String? about;
  final bool isOnline;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    this.status = UserStatus.available,
    required this.lastSeen,
    this.about,
    this.isOnline = false,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    UserStatus? status,
    DateTime? lastSeen,
    String? about,
    bool? isOnline,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
      about: about ?? this.about,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'status': status.name,
      'lastSeen': lastSeen.toIso8601String(),
      'about': about,
      'isOnline': isOnline,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      profileImage: json['profileImage'] as String?,
      status: UserStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => UserStatus.available,
      ),
      lastSeen: DateTime.parse(json['lastSeen'] as String),
      about: json['about'] as String?,
      isOnline: json['isOnline'] as bool? ?? false,
    );
  }

  String getStatusText() {
    if (isOnline) {
      switch (status) {
        case UserStatus.available:
          return 'En ligne';
        case UserStatus.busy:
          return 'Occupé';
        case UserStatus.away:
          return 'Absent';
        case UserStatus.doNotDisturb:
          return 'Ne pas déranger';
      }
    } else {
      final now = DateTime.now();
      final difference = now.difference(lastSeen);
      
      if (difference.inMinutes < 1) {
        return 'À l\'instant';
      } else if (difference.inHours < 1) {
        return 'Il y a ${difference.inMinutes} min';
      } else if (difference.inDays < 1) {
        return 'Il y a ${difference.inHours}h';
      } else {
        return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
      }
    }
  }
}

enum UserStatus {
  available,
  busy,
  away,
  doNotDisturb,
}