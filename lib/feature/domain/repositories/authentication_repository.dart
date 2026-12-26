import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';

abstract class AuthenticationRepository {
  Future<Either<AuthenticationFailure, User>> loginWithEmailAndPassword(
      String? email, String? password);
  Future<Either<AuthenticationFailure, void>> logOut();
  Either<AuthenticationFailure, User?> getCurrentUser();
  Either<AuthenticationFailure, bool> persistUser(User user);
}
