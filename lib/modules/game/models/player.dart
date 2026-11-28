import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// A player assigned to a team (optional, populated via "Split the teams for me").
class Player extends Equatable {
  const Player({required this.name});

  factory Player.fromJson(Map<String, dynamic> json) =>
      Player(name: validateString(json['name']));

  final String name;

  Map<String, dynamic> toJson() => {'name': name};

  @override
  List<Object?> get props => [name];
}
