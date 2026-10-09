import 'package:menu_kitchen_app/features/auth/domain/entities/staff_user.dart';

class StaffUserModel extends StaffUser {
  const StaffUserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required super.role,
  });

  factory StaffUserModel.fromJson(Map<String, dynamic> json) => StaffUserModel(
    id: json['id'] as int,
    username: json['username'] as String,
    fullName: json['full_name'] as String? ?? '',
    role: UserRole.values.byName(json['role'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'full_name': fullName,
    'role': role.name,
  };
}
