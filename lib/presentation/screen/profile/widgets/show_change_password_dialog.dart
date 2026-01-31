// Dialog for Editing Profile

import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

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
