import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Sometimes values are nested inside a "data" object, or flat. Handle both.
    final userJson = json['user'] ?? json['data']?['user'] ?? json;
    
    return UserModel(
      id: userJson['id']?.toString() ?? userJson['_id']?.toString() ?? '',
      email: userJson['email'] ?? '',
      fullName: userJson['full_name'] ?? userJson['fullName'] ?? userJson['name'] ?? '',
      role: userJson['role'] ?? 'field_user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
    };
  }
}
