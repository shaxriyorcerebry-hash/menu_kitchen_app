import 'package:fpdart/fpdart.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
