import 'package:shura_app_v1/feature/domain/entities/notification/notify.dart';

import '../../../../main.dart';

abstract class NotificationLocalDataSource {
  bool storeNotification(List<Notify> discussionList);
  bool deleteAllNotification();
  List<Notify> getAllNotification();
}

class NotificationLocalDataSourceImpl extends NotificationLocalDataSource {
  @override
  bool deleteAllNotification() {
    try {
      final notificationBox = objectBox.store.box<Notify>();
      notificationBox.removeAll();
      // print("*** (Local) Remove All Notification Successfully");
      logger.i('*** (Local) Remove All Notification Successfully');
      return true;
    } catch (e) {
      // print("*** (Local) Remove All Notification Failure");
      logger.e('*** (Local) Remove All Notification Failure');
    }
    return false;
  }

  @override
  List<Notify> getAllNotification() {
    List<Notify> notifications = [];
    try {
      final notificationBox = objectBox.store.box<Notify>();
      notifications = notificationBox.getAll();
      // notificationBox
      if (notifications.length > 0) {
        // print("*** (Local) Getting All Notifications Successfully ");
        logger.d('*** (Local) Getting All Notifications Successfully ');
        return notifications;
      } else {
        //print("*** (Local) There is No Notifications  ");
       logger.w('*** (Local) There is No Notifications ');
        return [];
      }
    } catch (e) {
     // print("*** (Local) Get All Notifications  Failure ");
      logger.e('*** (Local) Get All Notifications  Failure ');
      print(e);
    }
    return notifications;
  }

  @override
  bool storeNotification(List<Notify> notificationList) {
    try {
      final notificationBox = objectBox.store.box<Notify>();
      for (var item in notificationList) {
        notificationBox.put(item);
      }
      //print("*** (Local) Saved Notifications Successfully");
       logger.d('*** (Local) Saved Notifications Successfully');
      return true;
    } catch (e) {
    //  print("*** (Local) Save Notifications Failure ");
     logger.e('*** (Local) Save Notifications Failure ');
    }
    return false;
  }
}
