import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/repositories/authentication_repository.dart';

class PersistUser {
  final AuthenticationRepository? _authenticationRepository;

  PersistUser(this._authenticationRepository);

  Either<AuthenticationFailure, bool> save(User user) {
    return _authenticationRepository!.persistUser(user);
  }
}
