import 'package:fpdart/fpdart.dart';
import 'package:menu_courier_app/core/error/exceptions.dart';
import 'package:menu_courier_app/core/error/failures.dart';
import 'package:menu_courier_app/core/utils/typedefs.dart';

/// Repository metodlari uchun yagona xato chegarasi.
///
/// Datasource `try/catch` ishlatmaydi — xato shu yerda `Failure` ga aylanadi.
ResultFuture<T> guard<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on ServerException catch (e) {
    return Left(_fromServer(e));
  } on Exception catch (e) {
    return Left(UnknownFailure(e.toString()));
  }
}

Failure _fromServer(ServerException e) {
  final message = e.message;
  // Server matni bo'lsa — o'sha (masalan, qaysi buyurtma to'qnashdi), aks holda standart
  return switch (e.statusCode) {
    401 => message == null ? const AuthFailure() : AuthFailure(message),
    403 => message == null ? const RoleFailure() : RoleFailure(message),
    404 => message == null ? const NotFoundFailure() : NotFoundFailure(message),
    409 => message == null ? const ConflictFailure() : ConflictFailure(message),
    _ => message == null ? const UnknownFailure() : UnknownFailure(message),
  };
}
