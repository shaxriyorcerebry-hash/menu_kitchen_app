import 'package:menu_kitchen_app/features/auth/data/models/staff_user_model.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/auth_session.dart';

/// `POST /auth/login` javobi: token + foydalanuvchi (rol bilan).
class LoginResponseModel extends AuthSession {
  const LoginResponseModel({
    required super.accessToken,
    required StaffUserModel super.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        accessToken: json['access_token'] as String,
        user: StaffUserModel.fromJson(json['user'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'token_type': 'bearer',
    'user': (user as StaffUserModel).toJson(),
  };
}
