import 'package:shura_app_v1/feature/domain/entities/bookmark.dart';
import '../../../../main.dart';

abstract class BookmarkLocalDataSource{
  bool storeBookmarks(List<Bookmark> bookmarkList);
  bool deleteAllBookmarks();
  List<Bookmark> getAllBookmarks();
}

class BookmarkLocalDataSourceImpl extends BookmarkLocalDataSource{

  @override
  bool deleteAllBookmarks() {
    try {
      final box = objectBox.store.box<Bookmark>();
      box.removeAll();
      //print("*** (Local) Remove All Bookmarks Successfully");
       logger.i('*** (Local) Remove All Bookmarks Successfully');
      return true;
    } catch (e) {
     // print("*** (Local) Remove All Bookmarks Failure");
      logger.e('*** (Local) Remove All Bookmarks Failure');
    }
    return false;
  }

  @override
  List<Bookmark> getAllBookmarks() {
    List<Bookmark> bookmarks = [];
    try {
      final box = objectBox.store.box<Bookmark>();
      bookmarks = box.getAll();
      if (bookmarks.length > 0) {
       // print("*** (Local) Getting All Bookmarks Successfully ");
        logger.i('*** (Local) Getting All Bookmarks Successfully ');
        return bookmarks;
      } else {
       // print("*** (Local) There is No Bookmarks  ");
        logger.w('*** (Local) There is No Bookmarks');
        return [];
      }
    } catch (e) {
     // print("*** (Local) Get All Bookmarks  Failure ");
       logger.e('*** (Local) Get All Bookmarks  Failure ');
      print(e);
    }
    return bookmarks;
  }

  @override
  bool storeBookmarks(List<Bookmark> bookmarkList) {
    try {
      final box = objectBox.store.box<Bookmark>();
      for (var item in bookmarkList) {
        box.put(item);
      }
     // print("*** (Local) Saved Bookmarks Successfully");
       logger.i('*** (Local) Saved Bookmarks Successfully ');
      return true;
    } catch (e) {
     // print("*** (Local) Save Bookmarks Failure ");
     logger.e('*** (Local) Save Bookmarks Failure ');
    }
    return false;
  }

}