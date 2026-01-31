// Dialog for Editing Profile

import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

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
