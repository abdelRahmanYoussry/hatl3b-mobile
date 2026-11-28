import 'package:equatable/equatable.dart';

import 'user_model.dart';

class AppState extends Equatable {
  const AppState({this.user});

  final UserModel? user;

  bool get isLoggedIn => user != null;

  AppState copyWith({UserModel? user, bool clearUser = false}) =>
      AppState(user: clearUser ? null : user ?? this.user);

  @override
  List<Object?> get props => [user];
}
