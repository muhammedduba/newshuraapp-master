import 'json_read.dart';

class ShuraUser {
  const ShuraUser({required this.userId, this.name, this.email, this.token, this.image, this.wsId});

  final String? userId;
  final String? name;
  final String? email;
  final String? token;
  final String? image;
  final String? wsId;

  factory ShuraUser.fromJson(Map<String, dynamic> j) => ShuraUser(
        userId: jStr(j['_id']),
        name: jStr(j['name']),
        email: jStr(j['email']),
        token: jStr(j['token']),
        image: jStr(j['img']),
        wsId: jStr(j['wsId']),
      );

  Map<String, dynamic> toJson() =>
      {'_id': userId, 'name': name, 'email': email, 'token': token, 'img': image, 'wsId': wsId};

  ShuraUser copyWith({String? name, String? image, String? wsId}) => ShuraUser(
      userId: userId, name: name ?? this.name, email: email, token: token, image: image ?? this.image, wsId: wsId ?? this.wsId);

  String get initials {
    final parts = (name ?? email ?? '?').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters1;
    return parts.first.characters1 + parts[1].characters1;
  }
}

extension on String {
  String get characters1 => isEmpty ? '' : String.fromCharCode(runes.first).toUpperCase();
}
