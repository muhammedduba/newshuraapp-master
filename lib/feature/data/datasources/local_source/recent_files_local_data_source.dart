import 'package:shura_app_v1/feature/domain/entities/history.dart';
import '../../../../main.dart';

abstract class RecentFilesLocalDataSource {
  bool storeHistories(List<History> historyList);
  bool deleteAllHistories();
  List<History> getAllHistories();
}

class RecentFilesLocalDataSourceImpl extends RecentFilesLocalDataSource {
  @override
  bool deleteAllHistories() {
    try {
      final box = objectBox.store.box<History>();
      box.removeAll();
      // print("*** (Local) Remove All History Successfully");
      logger.i('*** (Local) Remove All History Successfully');
      return true;
    } catch (e) {
      //print("*** (Local) Remove All History Failure");
      logger.e('*** (Local) Remove All History Failure');
    }
    return false;
  }

  @override
  List<History> getAllHistories() {
    List<History> bookmarks = [];
    try {
      final box = objectBox.store.box<History>();
      bookmarks = box.getAll();
      if (bookmarks.length > 0) {
        //print("*** (Local) Getting All History Successfully ");
        logger.i('*** (Local) Getting All History Successfully ');
        return bookmarks;
      } else {
        // print("*** (Local) There is No History  ");
        logger.w('*** (Local) There is No History ');
        return [];
      }
    } catch (e) {
      //print("*** (Local) Get All History  Failure ");
      logger.e('*** (Local) Get All History  Failure ');
      print(e);
    }
    return bookmarks;
  }

  @override
  bool storeHistories(List<History> bookmarkList) {
    try {
      final box = objectBox.store.box<History>();
      for (var item in bookmarkList) {
        box.put(item);
      }
     // print("*** (Local) Saved History Successfully");
      logger.i('*** (Local) Saved History Successfully');
      return true;
    } catch (e) {
     // print("*** (Local) Save History Failure ");
      logger.e('*** (Local) Save History Failure');
    }
    return false;
  }
}
