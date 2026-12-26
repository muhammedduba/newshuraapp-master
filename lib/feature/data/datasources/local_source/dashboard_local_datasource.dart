import 'package:shura_app_v1/feature/domain/entities/file/discussion.dart';

import '../../../../main.dart';

abstract class DashboardLocalDataSource {
  bool storeDashboardDiscussion(List<Discussion> discussionList);
  bool deleteAllDashboardDiscussion({required String filter});
  List<Discussion> getAllDashboardDiscussions({required String filter});
}

class DashboardLocalDataSourceImpl extends DashboardLocalDataSource {
  @override
  List<Discussion> getAllDashboardDiscussions({required String filter}) {
    List<Discussion> discussions = [];
    try {
      final discussionsBox = objectBox.store.box<Discussion>();
      discussionsBox.getAll().forEach((element) {
        if (element.category == filter) {
          discussions.add(element);
        }
      });
      if (discussions.length > 0) {
        //print( "*** (Local) Getting All Discussions Successfully of Type $filter ");
        logger.i(
            '*** (Local) Getting All Discussions Successfully of Type $filter ');
        return discussions;
      } else {
        //print("*** (Local) There is No Discussion of Type $filter   ");
        logger.w(
            '*** (Local) There is No Discussion of Type $filter  ');
        return [];
      }
    } catch (e) {
      print("*** (Local) Get All Discussions  Failure of Type $filter");
      logger.e(
            '*** (Local) Get All Discussions  Failure of Type $filter ');
      print(e);
    }
    return discussions;
  }

  @override
  bool storeDashboardDiscussion(List<Discussion> discussionList) {
    try {
      final discussionBox = objectBox.store.box<Discussion>();
      for (var item in discussionList) {
        discussionBox.put(item);
      }
      // print("*** (Local) Saved Discussions Successfully");
      
      logger.i('*** (Local) Saved Discussions Successfully');
      return true;
    } catch (e) {
     // print("*** (Local) Save Discussions Failure ");
      logger.e('*** (Local) Save Discussions Failure');
    }
    return false;
  }

  @override
  bool deleteAllDashboardDiscussion({required String filter}) {
    try {
      final discussionBox = objectBox.store.box<Discussion>();
      discussionBox.getAll().forEach((element) {
        if (element.category == filter) {
          discussionBox.remove(element.id ?? -1);
        }
      });
     // print("*** (Local) Remove All Discussions Successfully of Type $filter");
      logger.i('*** (Local) Remove All Discussions Successfully of Type $filter');
      return true;
    } catch (e) {
      //print("*** (Local) Remove All Discussions Failure of Type $filter");
       logger.e('*** (Local) Remove All Discussions Failure of Type $filter');
    }
    return false;
  }
}
