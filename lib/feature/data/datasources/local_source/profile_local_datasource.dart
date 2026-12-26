// import 'package:shura_app_v1/core/errors/exceptions.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';
import 'package:shura_app_v1/main.dart';

abstract class ProfileLocalDataSource {
  // Future<User> getUserInfo();
  // Future<bool> updateUserInfo(User user);
  User? getUserInfo();
  bool updateUserInfo(User user);
}

class ProfileLocalDataSourceImp extends ProfileLocalDataSource {
  //final db = UserDatabase();

  @override
  // ignore: missing_return
  User? getUserInfo()  {
    // try {
    //   final user = await db.userDao.getUsers();
    //   print(("## ${user.last} ##"));
    //   return user.last;
    // } catch (e) {
    //   throw GetUserInfoException();
    // }
     try {
      final userBox = objectBox.store.box<User>();
      final userData = userBox.getAll();
      if (userData.isNotEmpty) {
       // print("*** (Local) Getting User Info Successfully ");
         logger.i('*** (Local) Getting User Info Successfully ');
        return userData.last;
      } else {
       // print("*** (Local) There is No Data in User Info ");
       logger.w('*** (Local) There is No Data in User Info');
        return null;
      }
    } catch (e) {
      //print("*** (Local) Get User Info Failure ");
      logger.e('*** (Local) Get User Info Failure ');
    }
 
  }


  @override
   bool updateUserInfo(User user){
    // try {
    //   await db.userDao.updateUser(user);
    //   return true;
    // } catch (e) {
    //   throw UpdateUserInfoException();
    // }
   try {
      final userBox = objectBox.store.box<User>();
      if (userBox.isEmpty()) {
        userBox.put(user);
        //print("*** (Local) Update User Successfully");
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
