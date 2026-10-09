import 'package:equatable/equatable.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/staff_user.dart';

class AuthSession extends Equatable {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final StaffUser user;

  @override
  List<Object?> get props => [accessToken, user];
}
