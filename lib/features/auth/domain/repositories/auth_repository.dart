import 'package:fpdart/fpdart.dart';
import 'package:menu_kitchen_app/core/utils/typedefs.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/auth_session.dart';

abstract interface class AuthRepository {
  /// Faqat `kitchen` roli o'tadi — boshqasi `ForbiddenRoleFailure`.
  ResultFuture<AuthSession> login({
    required String username,
    required String password,
  });

  ResultFuture<Unit> logout();
}
