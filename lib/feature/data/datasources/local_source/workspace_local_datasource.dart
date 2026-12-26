import 'package:shura_app_v1/feature/domain/entities/workspace/workspace.dart';

import '../../../../main.dart';

abstract class WorkspaceLocalDataSource {
  bool deleteWorkspaces();
  bool saveWorkspace(Workspace workspace);
  List<Workspace> getAllWorkspaces();
}

class WorkspaceLocalDataSourceImp extends WorkspaceLocalDataSource {
  @override
  bool deleteWorkspaces() {
    try {
      final workspaceBox = objectBox.store.box<Workspace>();
      if (workspaceBox.isEmpty()) {
        // print("*** (Local) There are No Workspace For Delete it");
        logger.w('*** (Local) There are No Workspace For Delete it');
        return false;
      } else {
        workspaceBox.removeAll();
        // print("*** (Local) Delete Workspace Successfully");
        logger.i('*** (Local) Delete Workspace Successfully');
        return true;
      }
    } catch (e) {
      // print("*** (Local) Delete Workspace Failure ");
      logger.e('*** (Local) Delete Workspace Failure ');
    }
    return false;
  }

  @override
  List<Workspace> getAllWorkspaces() {
    List<Workspace> workspacesList = [];
    try {
      final workspaceBox = objectBox.store.box<Workspace>();
      workspacesList = workspaceBox.getAll();
      if (workspacesList.isNotEmpty) {
        //  print("*** (Local) Getting  All Workspace Successfully ");
        logger.i('*** (Local) Getting  All Workspace Successfully');
      } else {
        // print("*** (Local) There is No Workspace  ");
        logger.w('*** (Local) There is No Workspace');
      }
    } catch (e) {
      //print("*** (Local) Get Workspace  Failure ");
      logger.e('*** (Local) Get Workspace  Failure');
      print(e);
    }
    return workspacesList;
  }

  @override
  bool saveWorkspace(Workspace workspace) {
    try {
      final workspaceBox = objectBox.store.box<Workspace>();
      if (workspaceBox.isEmpty()) {
        workspaceBox.put(workspace);
       // print("*** (Local) Saved Workspace Successfully");
         logger.i('*** (Local) Saved Workspace Successfully');
      } else {
        workspaceBox.removeAll();
        workspaceBox.put(workspace);
        //print( "*** (Local) Saved Workspace Successfully After Delete Previous One");
        logger.w('*** (Local) Saved Workspace Successfully After Delete Previous One');
      }
      return true;
    } catch (e) {
      //print("*** (Local) Save Workspace Failure ");
      logger.e('*** (Local) Save Workspace Failure');
    }
    return false;
  }
}
