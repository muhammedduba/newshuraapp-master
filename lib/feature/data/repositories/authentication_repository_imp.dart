import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/errors/exceptions.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/core/network/network_info.dart';
import 'package:shura_app_v1/feature/data/datasources/remotely_source/authentication_remotely_datasource.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/repositories/authentication_repository.dart';
import 'package:shura_app_v1/feature/data/datasources/local_source/authenticaion_local_datasource.dart';

class AuthenticationRepositoryImp extends AuthenticationRepository {
  final AuthenticationRemotelyDataSource? authenticationRemotelyDataSource;
  final AuthenticationLocalDataSource? authenticationLocalDataSource;
  final NetworkInfo? networkInfo;

  AuthenticationRepositoryImp(
      {this.networkInfo,
      this.authenticationRemotelyDataSource,
      this.authenticationLocalDataSource});

  @override
  Future<Either<AuthenticationFailure, User>> loginWithEmailAndPassword(
      String? email, String? password) async {
    if (await networkInfo!.isConnected) {
      try {
        final userData =
            await authenticationRemotelyDataSource!.userLogin(email, password);
        return Right(userData);
      } on EmailOrPasswordException {
        return Left(EmailPasswordFailure());
      }
    } else {
      return Left(NoInternetFailure());
    }
  }

  @override
  Either<AuthenticationFailure, User?> getCurrentUser()  {
    try {
     // final userData = await authenticationLocalDataSource.getCurrentUser();
      final userData =  authenticationLocalDataSource!.getCurrentUser();
      return Right(userData);
    } on GetUserInfoException {
      return Left(GetUserInfoFailure());
    }
  }

  @override
  Future<Either<AuthenticationFailure, void>> logOut() async {
    try {
      final logOut = await authenticationLocalDataSource!.userLogOut();
      return Right(logOut);
    } on DeleteUserException {
      return Left(DeleteUserFailure());
    }
  }

  @override
  Either<AuthenticationFailure, bool> persistUser(User user)  {
    try {
      authenticationLocalDataSource!.persistUser(user);
      return Right(true);
    } on PersistUserException {
      return Left(PersistUserFailure());
    }
  }
}
