import 'package:flutter/cupertino.dart';
//import 'package:moor/moor.dart';
import 'package:shura_app_v1/feature/domain/entities/authentication/user/user.dart';

class UserModel extends User {
  UserModel(
      {required userId,
      required name,
      required email,
      required password,
      required token,
      required image,
      required wsId})
      : super(
            userId: userId,
            name: name,
            email: email,
            password: password,
            token: token,
            image: image,
            wsId: wsId);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['_id'],
      name: (json['name']),
      email: (json['email']),
      token: (json['token']),
      image: (json['img']),
      wsId: (json['wsId']),
      password: null,
    );
  }

  // Map<String, dynamic> toJson({ValueSerializer serializer}) {
  //   return {
  //     '_id': id,
  //     'name': name,
  //     'email': email,
  //     'password': password,
  //     'token': token,
  //     'img': image,
  //     'wsId': wsId,
  //   };
  // }

}
