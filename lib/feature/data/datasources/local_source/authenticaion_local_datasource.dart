import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/main.dart';

abstract class AuthenticationLocalDataSource {
  User? getCurrentUser();
  bool userLogOut();
  bool persistUser(User user);
  bool updateUser(User user);
}

class AuthenticationLocalDataSourceImp extends AuthenticationLocalDataSource {
  @override
  User? getCurrentUser() {
    List<User> users = [];
    try {
      final userBox = objectBox.store.box<User>();
      users = userBox.getAll();
      if (users.isNotEmpty) {
        // print("*** (Local) Getting CurrentUser Successfully ");
        logger.i('(Local) Getting CurrentUser Successfully');
        return users.last;
      } else {
        // print("*** (Local) There is No User  ");
        logger.w('(Local) There is No User');
        return null;
      }
    } catch (e) {
      // print("*** (Local) Get User  Failure ");
       print(e);
      logger.e('(Local) Get User  Failure');
    }
    return users.last;
  }

  @override
  bool userLogOut() {
    try {
      final userBox = objectBox.store.box<User>();
      if (userBox.isEmpty()) {
        //  print("*** (Local) There are No User For Delete it");
        logger.w('*** (Local) There are No User For Delete it');
        return false;
      } else {
        userBox.removeAll();
        // print("*** (Local) Delete User Successfully");
        logger.i('*** (Local) Delete User Successfully');
        return true;
      }
    } catch (e) {
      // print("*** (Local) Delete User Failure ");
      logger.e('*** (Local) Delete User Failure');
    }
    return false;
  }

  @override
  bool persistUser(User user) {
    try {
      final userBox = objectBox.store.box<User>();
      if (userBox.isEmpty()) {
        userBox.put(user);
        //print("*** (Local) Saved User Successfully");
        logger.i('*** (Local) Saved User Successfully');
      } else {
        userBox.removeAll();
        userBox.put(user);
      //  print("*** (Local) Saved User Successfully After Delete Previous One");
        logger
            .d('*** (Local) Saved User Successfully After Delete Previous One');
      }
      return true;
    } catch (e) {
     // print("*** (Local) Save User Failure ");
      logger.e('*** (Local) Save User Failure ');
    }
    return false;
  }

  @override
  bool updateUser(User user) {
    try {
      final userBox = objectBox.store.box<User>();
      if (userBox.isEmpty()) {
        userBox.put(user);
       // print("*** (Local) Update User Successfully");
        logger.i('*** (Local) Update User Successfully');
      } else {
        userBox.removeAll();
        userBox.put(user);
       // print("*** (Local) Update User Successfully");
        logger.i('*** (Local) Update User Successfully');
      }
      return true;
    } catch (e) {
     // print("*** (Local) Update User Failure ");
      logger.e('*** (Local) Update User Failure');
    }
    return false;
  }
}
