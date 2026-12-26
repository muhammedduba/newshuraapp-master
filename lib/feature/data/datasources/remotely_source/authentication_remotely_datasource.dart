import 'package:shura_app_v1/feature/common/constants/app_constants.dart';
import 'package:shura_app_v1/core/utilities/shared_prefrences.dart';
import 'package:shura_app_v1/feature/data/core/user_api_client.dart';
import 'package:shura_app_v1/feature/data/models/user_model.dart';

abstract class AuthenticationRemotelyDataSource {
  Future<UserModel> userLogin(String? email, String? password);
}

class AuthenticationRemotelyDataSourceImp
    extends AuthenticationRemotelyDataSource {
  UserApiClient? apiClient;

  AuthenticationRemotelyDataSourceImp(this.apiClient);

  @override
  Future<UserModel> userLogin(String? email, String? password) async {
    final userResponse =
        await apiClient!.login(email: email, password: password);
    final user = UserModel.fromJson(userResponse);
    await spSetValue(AppConstants.TOKEN, user.token);
    await spSetValue(AppConstants.WORK_SPACE_ID, user.wsId);
    return user;
  }
}
