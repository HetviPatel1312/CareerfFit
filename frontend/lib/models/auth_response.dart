import 'user.dart';

class AuthResponse {
  final String token;
  final String type;
  final int userId;
  final String email;
  final String firstName;
  final String lastName;

  AuthResponse({
    required this.token,
    required this.type,
    required this.userId,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      type: json['type'],
      userId: json['userId'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
    );
  }

  User toUser() {
    return User(
      id: userId,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: 'USER', // Default role for auth response
      createdAt: DateTime.now(),
    );
  }
}

