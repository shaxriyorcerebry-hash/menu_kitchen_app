import 'package:fpdart/fpdart.dart';
import 'package:menu_kitchen_app/core/error/exceptions.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/core/utils/typedefs.dart';

/// Repository metodlari uchun yagona xato chegarasi.
///
/// Datasource `try/catch` ishlatmaydi — xato shu yerda `Failure` ga aylanadi.
ResultFuture<T> guard<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on Exception catch (e) {
    return Left(mapExceptionToFailure(e));
  }
}

/// HTTP kodlari kontraktdagi ma'noga mos `Failure` ga aylanadi.
/// Oqim (stream) xatolari ham shu funksiyadan o'tadi.
Failure mapExceptionToFailure(Object error) => switch (error) {
  Failure() => error,
  ServerException(statusCode: 401, :final message) =>
    message == null ? const AuthFailure() : AuthFailure(message),
  ServerException(statusCode: 403, :final message) =>
    message == null
        ? const ForbiddenRoleFailure()
        : ForbiddenRoleFailure(message),
  ServerException(statusCode: 404, :final message) =>
    message == null ? const NotFoundFailure() : NotFoundFailure(message),
  ServerException(statusCode: 409, :final message) =>
    message == null ? const ConflictFailure() : ConflictFailure(message),
  StreamDisconnectedException() => const ConnectionFailure(),
  _ => const UnknownFailure(),
};
