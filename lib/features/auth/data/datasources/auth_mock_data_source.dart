import 'package:menu_kitchen_app/core/error/exceptions.dart';
import 'package:menu_kitchen_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_kitchen_app/features/auth/data/models/login_response_model.dart';

/// Backend hali yo'q — admin bergan akkauntlar simulyatsiyasi.
///
/// `courier` akkaunti rol bloki (faqat oshxona) ni ko'rsatish uchun.
class AuthMockDataSource implements AuthDataSource {
  const AuthMockDataSource({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  static const _accounts =
      <String, ({String password, Map<String, dynamic> user})>{
        'kitchen': (
          password: 'kitchen123',
          user: {
            'id': 101,
            'username': 'kitchen',
            'full_name': 'Oshxona xodimi',
            'role': 'kitchen',
          },
        ),
        'courier': (
          password: 'courier123',
          user: {
            'id': 201,
            'username': 'courier',
            'full_name': 'Kuryer',
            'role': 'courier',
          },
        ),
      };

  @override
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final account = _accounts[username.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const ServerException(401, 'Login yoki parol noto\'g\'ri.');
    }
    return LoginResponseModel.fromJson({
      'access_token': 'mock-token-${account.user['id']}',
      'token_type': 'bearer',
      'user': account.user,
    });
  }
}
