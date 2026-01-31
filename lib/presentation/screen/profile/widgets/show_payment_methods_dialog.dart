// Dialog for Editing Profile

import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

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
