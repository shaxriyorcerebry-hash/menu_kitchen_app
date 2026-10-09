import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:menu_kitchen_app/features/auth/data/models/login_response_model.dart';
import 'package:menu_kitchen_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:menu_kitchen_app/features/auth/domain/entities/staff_user.dart';
import 'package:menu_kitchen_app/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  const repository = AuthRepositoryImpl(
    AuthMockDataSource(delay: Duration.zero),
  );

  group('AuthRepositoryImpl', () {
    test('oshxona akkaunti — sessiya, rol kitchen', () async {
      final result = await repository.login(
        username: ' Kitchen ',
        password: 'kitchen123',
      );
      final session = result.getOrElse((f) => fail('Right kutilgan: $f'));
      expect(session.user.role, UserRole.kitchen);
      expect(session.accessToken, isNotEmpty);
    });

    test('kuryer akkaunti — ForbiddenRoleFailure', () async {
      final result = await repository.login(
        username: 'courier',
        password: 'courier123',
      );
      final failure = result.getLeft().toNullable();
      expect(failure, isA<ForbiddenRoleFailure>());
      expect(failure?.message, 'Bu ilova faqat oshxona xodimlari uchun');
    });

    test('noto\'g\'ri parol — AuthFailure (401)', () async {
      final result = await repository.login(
        username: 'kitchen',
        password: 'xato',
      );
      expect(result.getLeft().toNullable(), isA<AuthFailure>());
    });
  });

  test('LoginResponseModel — JSON ↔ model', () {
    final json = {
      'access_token': 't',
      'token_type': 'bearer',
      'user': {
        'id': 7,
        'username': 'kitchen',
        'full_name': 'Oshpaz',
        'role': 'kitchen',
      },
    };
    final model = LoginResponseModel.fromJson(json);
    expect(model.user.fullName, 'Oshpaz');
    expect(model.user.role, UserRole.kitchen);
    expect(model.toJson(), json);
  });

  group('AuthCubit', () {
    test('kirish → authenticated, chiqish → unauthenticated', () async {
      final cubit = AuthCubit(repository);
      final states = expectLater(
        cubit.stream.map((s) => s.status),
        emitsInOrder([
          AuthStatus.submitting,
          AuthStatus.authenticated,
          AuthStatus.unauthenticated,
        ]),
      );
      await cubit.login(username: 'kitchen', password: 'kitchen123');
      expect(cubit.state.isAuthenticated, isTrue);
      await cubit.logout();
      await states;
      expect(cubit.state.session, isNull);
      await cubit.close();
    });

    test('kuryer — kirmaydi, rol xabari ko\'rsatiladi', () async {
      final cubit = AuthCubit(repository);
      await cubit.login(username: 'courier', password: 'courier123');
      expect(cubit.state.isAuthenticated, isFalse);
      expect(cubit.state.status, AuthStatus.unauthenticated);
      expect(
        cubit.state.errorMessage,
        'Bu ilova faqat oshxona xodimlari uchun',
      );
      await cubit.close();
    });
  });
}
