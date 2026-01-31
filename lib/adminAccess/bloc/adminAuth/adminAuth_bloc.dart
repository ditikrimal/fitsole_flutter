import 'package:fitsole_flutter/adminAccess/services/adminAuth_services.dart';
import 'package:fitsole_flutter/data/local_storage/secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'adminAuth_event.dart';
import 'adminAuth_state.dart';

class AdminAuthBloc extends Bloc<AdminAuthEvent, AdminAuthState> {
  final AdminAuthServices adminService;

  AdminAuthBloc(this.adminService) : super(AdminAuthInitial()) {
    // Admin account retrieval event
    on<RetrieveAdminEvent>((event, emit) async {
      emit(AdminAuthLoading());
      try {
        final adminUser = await adminService.getAdminUsers();
        emit(AdminRetrieved(adminUser));
      } catch (e) {
        emit(AdminAuthFailure(e.toString(), 'Error'));
      }
    });
    // Admin account creation event
    on<CreateAdminEvent>((event, emit) async {
      emit(AdminAuthLoading());
      try {
        final admin = await adminService.createAdmin(
          username: event.username,
          password: event.password,
        );
        emit(AdminAuthCreated(admin));
      } catch (e) {
        emit(AdminAuthFailure(e.toString(), 'Error'));
      }
    });

    // Admin login event
    on<LoginAdminEvent>((event, emit) async {
      emit(AdminAuthLoading());
      try {
        final adminUser = await adminService.loginAdmin(
          username: event.username,
          password: event.password,
        );
        print('AdminUser: $adminUser');
        // Emit the logged-in state with the AdminUser
        emit(AdminAuthLoggedIn(adminUser));
      } catch (e) {
        emit(AdminAuthFailure(e.toString(), 'Error'));
      }
    });

    // Admin logout event
    on<LogoutAdminEvent>((event, emit) async {
      try {
        secureStorage.deleteAdminSecureStorage();
        emit(AdminAuthLoggedOut());
      } catch (e) {
        emit(AdminAuthFailure(e.toString(), 'Error'));
      }
    });
  }
}
