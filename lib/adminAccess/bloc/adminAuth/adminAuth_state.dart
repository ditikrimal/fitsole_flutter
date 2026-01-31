import 'package:equatable/equatable.dart';
import 'package:fitsole_flutter/adminAccess/models/AdminUser.dart';

// Abstract State
abstract class AdminAuthState extends Equatable {
  const AdminAuthState();

  @override
  List<Object> get props => [];
}

// Initial State
class AdminAuthInitial extends AdminAuthState {}

// Loading State
class AdminAuthLoading extends AdminAuthState {}

// Admin Created State
class AdminAuthCreated extends AdminAuthState {
  final AdminUser admin;

  const AdminAuthCreated(this.admin);

  @override
  List<Object> get props => [admin];
}

// Admin Logged In State
class AdminAuthLoggedIn extends AdminAuthState {
  final AdminUser admin;

  const AdminAuthLoggedIn(this.admin);

  @override
  List<Object> get props => [admin];
}

class AdminRetrieved extends AdminAuthState {
  final List<AdminUser> adminUsers;

  const AdminRetrieved(this.adminUsers);

  @override
  List<Object> get props => [adminUsers];
}

// Admin Logged Out State
class AdminAuthLoggedOut extends AdminAuthState {}

// Failure State
class AdminAuthFailure extends AdminAuthState {
  final String errorStatus;
  final String error;

  const AdminAuthFailure(this.error, this.errorStatus);

  @override
  List<Object> get props => [error];
}
