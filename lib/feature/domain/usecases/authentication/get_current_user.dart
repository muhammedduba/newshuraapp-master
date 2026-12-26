import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/repositories/authentication_repository.dart';

class GetCurrentUser {
  AuthenticationRepository? _authenticationRepository;

  GetCurrentUser(this._authenticationRepository);

  Either<AuthenticationFailure, User?> getCurrentUser() {
    return _authenticationRepository!.getCurrentUser();
  }
}
