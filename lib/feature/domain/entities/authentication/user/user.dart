import 'package:objectbox/objectbox.dart';

@Entity()
class User {
  @Id()
  int? id;
  String? userId;
  String? name;
  String? email;
  String? password;
  String? image;
  String? token;
  String? wsId;

  User(
      {this.id,
      this.userId,
      this.name,
      this.email,
      this.password,
      this.image,
      this.token,
      this.wsId});

  // factory User.fromJson(Map<String, dynamic> json) {
  //   return User(
  //       userId: json['user_id'],
  //       wsId: json['ws_id'],
  //       name: json['name'],
  //       token: json['token'],
  //       image: json['image'],
  //       email: json['email'],
  //       password: json['password']);
  // }
}
