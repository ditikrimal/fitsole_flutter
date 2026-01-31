part of 'user_bloc.dart';

@immutable
abstract class UserEvent {}

class OnAddNewUser extends UserEvent {
  final String username;
  final String email;
  final String password;

  OnAddNewUser(this.username, this.email, this.password);
}

class OnVerifyOTPEvent extends UserEvent {
  final String otp;
  final String email;
  OnVerifyOTPEvent(this.otp, this.email);
}

class OnGetUserEvent extends UserEvent {}
