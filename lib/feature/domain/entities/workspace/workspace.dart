// import 'package:moor_flutter/moor_flutter.dart';

// part 'workspace.g.dart';

// class Workspaces extends Table {
//   IntColumn get id => integer().autoIncrement()();

//   TextColumn get workspaceId => text().nullable().withLength(min: 1, max: 50)();

//   TextColumn get name => text().nullable().withLength(min: 1, max: 50)();

//   TextColumn get image => text().nullable().withLength(min: 1, max: 500)();

//   TextColumn get placeName => text().nullable().withLength(min: 1, max: 50)();

//   IntColumn get memberCount => integer().nullable()();

//   IntColumn get newMessage => integer().nullable()();

//   IntColumn get newMention => integer().nullable()();
// }

// // This annotation tells the code generator which tables this DB works with
// @UseMoor(tables: [Workspaces], daos: [WorkspaceDao])
// // _$AppDatabase is the name of the generated class
// class WorkspaceDatabase extends _$WorkspaceDatabase {
//   WorkspaceDatabase()
//       // Specify the location of the database file
//       : super((FlutterQueryExecutor.inDatabaseFolder(
//           path: 'workspace_db.sqlite',
//           // Good for debugging - prints SQL in the console
//           logStatements: true,
//         )));

//   // Bump this when changing tables and columns.
//   // Migrations will be covered in the next part.
//   @override
//   int get schemaVersion => 1;
// }

// @UseDao(
//     tables: [Workspaces],
//     queries: {'deleteAllWorkspaces': 'delete From workspaces'})
// class WorkspaceDao extends DatabaseAccessor<WorkspaceDatabase>
//     with _$WorkspaceDaoMixin {
//   final WorkspaceDatabase db;

//   WorkspaceDao(this.db) : super(db);

//   Future<List<Workspace>> getWorkspaces() => select(workspaces).get();

//   Future insertWorkspace(Workspace workspace) =>
//       into(workspaces).insert(workspace);

//   Future updateWorkspace(Workspace workspace) =>
//       update(workspaces).replace(workspace);

// // Future deleteUser(User user) => delete(users).delete(user);
// }

// import 'package:moor_flutter/moor_flutter.dart';

// part 'user.g.dart';

// class Users extends Table {
// // autoIncrement automatically sets this to be the primary key
//   IntColumn get id => integer().autoIncrement()();
//   TextColumn get userId => text().withLength(min: 1, max: 50)();
//   TextColumn get name => text().withLength(min: 1, max: 50)();
//   TextColumn get email => text().withLength(min: 1, max: 50)();
//   TextColumn get password => text().withLength(min: 1, max: 50).nullable()();
//   TextColumn get image => text().withLength(min: 1, max: 500)();
//   TextColumn get token => text().withLength(min: 1, max: 500)();
//   TextColumn get wsId => text().withLength(min: 1, max: 100)();
// }

// @UseMoor(tables: [Users], daos: [UserDao])
// // _$AppDatabase is the name of the generated class
// class UserDatabase extends _$UserDatabase {
//   UserDatabase()
//       // Specify the location of the database file
//       : super((FlutterQueryExecutor.inDatabaseFolder(
//           path: 'user_db.sqlite',
//           // Good for debugging - prints SQL in the console
//           logStatements: true,
//         )));

//   // Bump this when changing tables and columns.
//   // Migrations will be covered in the next part.
//   @override
//   int get schemaVersion => 1;
// }

// @UseDao(tables: [
//   Users
// ], queries: {
//   'deleteUser': 'delete From users;',
//   'getNumUser': 'select count(id) from users',
//   'getUserInfo': 'select * from users '
// })
// class UserDao extends DatabaseAccessor<UserDatabase> with _$UserDaoMixin {
//   final UserDatabase db;

//   UserDao(this.db) : super(db);

//   Future<List<User>> getUsers() => select(users).get();

//   Future insertUser(User user) => into(users).insert(user);

//   Future updateUser(User user) => update(users).replace(user);

//   // Future deleteUser(User user) => delete(users).delete(user);
// }
import 'package:objectbox/objectbox.dart';

@Entity()
class Workspace {
  @Id()
  int? id;
   String? workspaceId;
   String? name;
   String? image;
   String?  placeName;
   int? memberCount;
   int? newMessage;
   int? newMention;

 Workspace(
      {this.id,
      this.workspaceId,
      this.name,
      this.image,
      this. placeName,
      this.memberCount,
      this.newMessage,
      this.newMention});

  }