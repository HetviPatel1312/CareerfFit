class User {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String? profileImage;
  final String role;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.profileImage,
    required this.role,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle createdAt parsing with fallback
    DateTime createdAt;
    try {
      createdAt = DateTime.parse(json['createdAt']);
    } catch (e) {
      // If parsing fails, use current time as fallback
      createdAt = DateTime.now();
    }
    
    // Handle role - it might come as an object or string
    String roleValue = 'USER';
    if (json['role'] != null) {
      if (json['role'] is String) {
        roleValue = json['role'];
      } else if (json['role'] is Map) {
        roleValue = json['role']['name'] ?? 'USER';
      }
    }
    
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      profileImage: json['profileImage'],
      role: roleValue,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'profileImage': profileImage,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get fullName => '$firstName $lastName';
}

