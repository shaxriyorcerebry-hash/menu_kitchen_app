import 'package:menu_kitchen_app/features/auth/data/models/login_response_model.dart';

/// `POST /auth/login`. Hozir mock, backend tayyor bo'lganda remote bilan
/// almashadi — repository o'zgarmaydi.
abstract interface class AuthDataSource {
  /// Noto'g'ri login/parol → `ServerException(401)`.
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  });
}
