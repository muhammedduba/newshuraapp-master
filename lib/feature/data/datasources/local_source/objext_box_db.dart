import 'package:path_provider/path_provider.dart';

import '../../../../objectbox.g.dart';

class ObjectBoxDB {
  /// The Store of this app.
  final Store store;

  ObjectBoxDB._create(this.store) {
    // Add any additional setup code, e.g. build queries.
  }

  /// Create an instance of ObjectBox to use throughout the app.
  static Future<ObjectBoxDB> create() async {
    // Future<Store> openStore() {...} is defined in the generated objectbox.g.dart
    final dir = await getApplicationDocumentsDirectory();
    final store = await openStore(directory: dir.path + "/objectbox");
    return ObjectBoxDB._create(store);
  }
}
