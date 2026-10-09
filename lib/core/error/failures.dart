import 'package:equatable/equatable.dart';

/// Foydalanuvchiga ko'rsatiladigan xatolar ierarxiyasi.
///
/// `sealed` — UI `switch` bilan to'liq ishlov bera oladi.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ma\'lumot topilmadi.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Kutilmagan xatolik yuz berdi.']);
}

/// 401 — login/parol noto'g'ri yoki sessiya tugagan.
final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Login yoki parol noto\'g\'ri.']);
}

/// Akkaunt to'g'ri, lekin roli bu ilovaga mos emas (masalan, kuryer).
final class ForbiddenRoleFailure extends Failure {
  const ForbiddenRoleFailure([
    super.message = 'Bu ilova faqat oshxona xodimlari uchun',
  ]);
}

/// 409 — holat o'tishi qoidaga zid (BR-14), masalan `ready → ready`.
final class ConflictFailure extends Failure {
  const ConflictFailure([
    super.message = 'Buyurtma holati o\'zgargan. Ro\'yxat yangilandi.',
  ]);
}

/// Server bilan aloqa uzildi (real-time oqim, tarmoq).
final class ConnectionFailure extends Failure {
  const ConnectionFailure([super.message = 'Server bilan aloqa uzildi.']);
}
