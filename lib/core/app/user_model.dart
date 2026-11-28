import 'package:equatable/equatable.dart';

import '../utils/data_utils.dart';

/// Minimal user. Extend it once auth is designed (guest play, phone, social...).
class UserModel extends Equatable {
  const UserModel({required this.id, required this.name, required this.token});

  final String id;
  final String name;
  final String token;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: validateString(json['id']),
        name: validateString(json['name']),
        token: validateString(json['token']),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'token': token};

  @override
  List<Object?> get props => [id, name, token];
}
