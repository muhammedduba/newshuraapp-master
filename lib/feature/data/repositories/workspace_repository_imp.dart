import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/errors/exceptions.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/core/network/network_info.dart';
import 'package:shura_app_v1/feature/data/datasources/local_source/workspace_local_datasource.dart';
import 'package:shura_app_v1/feature/data/datasources/remotely_source/workspace_remotely_datasource.dart';
import 'package:shura_app_v1/feature/domain/entities/workspace_contact.dart';
import 'package:shura_app_v1/feature/domain/repositories/workspace_repository.dart';

class WorkspaceRepositoryImp extends WorkspaceRepository {
  final WorkspaceLocalDataSource? workspaceLocalDataSource;
  final WorkspaceRemotelyDataSource? workspaceRemotelyDataSource;
  final NetworkInfo? networkInfo;

  WorkspaceRepositoryImp(
      {required this.workspaceLocalDataSource,
      required this.workspaceRemotelyDataSource,
      required this.networkInfo});

  @override
  Future<Either<AuthenticationFailure, WorkspaceAndContact>>
      getAllWorkspaces() async {
    if (await networkInfo!.isConnected) {
      try {
        final userData = await workspaceRemotelyDataSource!.getAllWorkspaces();
        if (userData != null) {
          //save data in local data base
          workspaceLocalDataSource!.deleteWorkspaces();

          userData.workspaces!.forEach((element) {
            workspaceLocalDataSource!.saveWorkspace(element);
          });

          return Right(userData);
        } else {
          return Left(GetWorkspacesFailure());
        }
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      final workspaceData = workspaceLocalDataSource!.getAllWorkspaces();
      final userData = new WorkspaceAndContact(
        workspaces: workspaceData,
      );

      if (userData != null) {
        return Right(userData);
      } else {
        return Left(NoInternetFailure());
      }
    }
  }
}
