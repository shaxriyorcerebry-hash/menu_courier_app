import 'package:fpdart/fpdart.dart';
import 'package:menu_courier_app/core/error/failures.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
