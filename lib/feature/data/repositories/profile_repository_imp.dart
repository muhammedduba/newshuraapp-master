import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/errors/exceptions.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/core/network/network_info.dart';
import 'package:shura_app_v1/feature/data/datasources/local_source/authenticaion_local_datasource.dart';
import 'package:shura_app_v1/feature/data/datasources/local_source/profile_local_datasource.dart';
import 'package:shura_app_v1/feature/data/datasources/remotely_source/profile_remotely_datasource.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/feature/domain/repositories/profile_repository.dart';

class ProfileRepositoryImp extends ProfileRepository {
  final ProfileRemotelyDataSource? profileRemotelyDataSource;
  final ProfileLocalDataSource? profileLocalDataSource;
  final AuthenticationLocalDataSource? authenticationLocalDataSource;
  final NetworkInfo? networkInfo;

  ProfileRepositoryImp(
      {this.profileRemotelyDataSource,
      this.authenticationLocalDataSource,
      this.profileLocalDataSource,
      this.networkInfo});

  @override
  Future<Either<AuthenticationFailure, bool>> updateUserInfo(
      String? name, String? image) async {
    if (await networkInfo!.isConnected) {
      try {
        final userData =
            await profileRemotelyDataSource!.updateUserInfo(name, image);
        User user = authenticationLocalDataSource!.getCurrentUser()!;
        //update user name and user image in local data source
        user.name = userData.name;
        if (userData.image != null) user.image = userData.image;
        authenticationLocalDataSource!.updateUser(user);
        return Right(true);
      } on UpdateUserInfoException {
        return Left(UpdateUserInfoFailure());
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(NoInternetFailure());
    }
  }

  @override
  Future<Either<AuthenticationFailure, User?>> getUserInfo() async {
    try {
      User? user = authenticationLocalDataSource!.getCurrentUser();
      //update user name and user image in local data source
      return Right(user);
    } on GetUserInfoException {
      return Left(GetUserInfoFailure());
    }
  }
}
