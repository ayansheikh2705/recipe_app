import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStartedEvent extends AuthEvent {}

class LoginSubmittedEvent extends AuthEvent {
  final String username;
  final String password;

  const LoginSubmittedEvent(this.username, this.password);

  @override
  List<Object?> get props => [username, password];
}

class LogoutRequestedEvent extends AuthEvent {}

class AuthStatusChangedEvent extends AuthEvent {
  final bool isAuthenticated;

  const AuthStatusChangedEvent(this.isAuthenticated);

  @override
  List<Object?> get props => [isAuthenticated];
}
