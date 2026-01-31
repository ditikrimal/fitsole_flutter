// Dialog for Editing Profile
import 'package:fitsole_flutter/domain/blocs/Auth/auth_bloc.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/screen/login/login_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> showEditProfileDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColorFitsole,
                ),
              ),
              SizedBox(height: 20),
              buildTextField(
                label: 'Full Name',
                hintText: GlobalUser().user!.fullName,
                icon: Icons.person_outline,
              ),
              SizedBox(height: 15),
              buildTextField(
                label: 'Email',
                hintText: GlobalUser().user!.email,
                icon: Icons.email_outlined,
              ),
              SizedBox(height: 25),
              buildProfileButton(
                text: 'Save Changes',
                onPressed: () {
                  // Save changes logic
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Dialog for Changing Password
Future<void> showChangePasswordDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Change Password',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColorFitsole,
                ),
              ),
              SizedBox(height: 20),
              buildTextField(
                label: 'Current Password',
                isPassword: true,
                icon: Icons.lock_outline,
              ),
              SizedBox(height: 15),
              buildTextField(
                label: 'New Password',
                isPassword: true,
                icon: Icons.lock_reset,
              ),
              SizedBox(height: 15),
              buildTextField(
                label: 'Confirm New Password',
                isPassword: true,
                icon: Icons.lock_outline,
              ),
              SizedBox(height: 25),
              buildProfileButton(
                text: 'Change Password',
                onPressed: () {
                  // Change password logic
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Dialog for Managing Addresses
Future<void> showManageAddressesDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Manage Addresses',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColorFitsole,
                ),
              ),
              SizedBox(height: 20),
              ListTile(
                title: Text('Home'),
                subtitle: Text('123 Main St, Springfield'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Remove address logic
                  },
                ),
              ),
              ListTile(
                title: Text('Office'),
                subtitle: Text('456 Work St, Springfield'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Remove address logic
                  },
                ),
              ),
              SizedBox(height: 20),
              buildProfileButton(
                text: 'Add New Address',
                onPressed: () {
                  // Add new address logic
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Dialog for Managing Payment Methods
Future<void> showPaymentMethodsDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Payment Methods',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColorFitsole,
                ),
              ),
              SizedBox(height: 20),
              ListTile(
                title: Text('Visa **** 1234'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Remove payment method logic
                  },
                ),
              ),
              ListTile(
                title: Text('Mastercard **** 5678'),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Remove payment method logic
                  },
                ),
              ),
              SizedBox(height: 20),
              buildProfileButton(
                text: 'Add New Payment Method',
                onPressed: () {
                  // Add new payment method logic
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Dialog for Confirming Logout
Future<bool?> showConfirmLogoutDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 50,
                color: ColorsFrave.primaryColorFitsole,
              ),
              SizedBox(height: 20),
              Text(
                'Logout from Fitsole?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColorFitsole,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Are you sure you want to logout from Fitsole?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      BlocProvider.of<AuthBloc>(context).add(LogOutEvent());
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => SignInPage()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
