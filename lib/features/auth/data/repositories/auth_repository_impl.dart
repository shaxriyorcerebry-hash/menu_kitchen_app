import 'package:fpdart/fpdart.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/core/utils/guard.dart';
import 'package:menu_kitchen_app/core/utils/typedefs.dart';
import 'package:menu_kitchen_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/auth_session.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/staff_user.dart';
import 'package:menu_kitchen_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthDataSource _dataSource;

  // TODO(ADR): HTTP klient tanlangach token flutter_secure_storage ga
  // yoziladi va har so'rovga `Authorization: Bearer` qo'shiladi.
  // Hozir sessiya faqat xotirada (AuthCubit) — ilova qayta ochilsa login.
  @override
  ResultFuture<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final result = await guard(
      () => _dataSource.login(username: username, password: password),
    );
    // `/auth/login` hamma xodimga token beradi — rolni klient tekshiradi
    return result.flatMap(
      (session) => session.user.role == UserRole.kitchen
          ? Right(session)
          : const Left(ForbiddenRoleFailure()),
    );
  }

  @override
  ResultFuture<Unit> logout() async => const Right(unit);
}
