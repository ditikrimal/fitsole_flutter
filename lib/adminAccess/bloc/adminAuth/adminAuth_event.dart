import 'package:equatable/equatable.dart';

// Abstract Event
abstract class AdminAuthEvent extends Equatable {
  const AdminAuthEvent();

  @override
  List<Object> get props => [];
}

// Create Admin Event
class CreateAdminEvent extends AdminAuthEvent {
  final String username;
  final String password;

  const CreateAdminEvent({
    required this.username,
    required this.password,
  });

  @override
  List<Object> get props => [username, password];
}

class RetrieveAdminEvent extends AdminAuthEvent {}

// Login Admin Event
class LoginAdminEvent extends AdminAuthEvent {
  final String username;
  final String password;

  const LoginAdminEvent({
    required this.username,
    required this.password,
  });

  @override
  List<Object> get props => [username, password];
}

// Logout Admin Event
class LogoutAdminEvent extends AdminAuthEvent {}
