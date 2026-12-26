import 'package:dartz/dartz.dart';
import 'package:shura_app_v1/core/failure/failures.dart';
import 'package:shura_app_v1/feature/domain/entities/workspace_contact.dart';

abstract class WorkspaceRepository {
  Future<Either<AuthenticationFailure, WorkspaceAndContact>> getAllWorkspaces();
}
