import 'dart:ui';

import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

Widget buildProfileOption({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  Color color = ColorsFrave.primaryColorFitsole,
}) {
  return ListTile(
    leading: Icon(icon, color: color),
    title: Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    ),
    trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey),
    onTap: onTap,
  );
}

Widget buildProfileButton({
  required String text,
  required VoidCallback onPressed,
  Color buttonColor = ColorsFrave.primaryColorFitsole,
  Color textColor = Colors.white,
  double fontSize = 16.0,
  FontWeight fontWeight = FontWeight.bold,
  double borderRadius = 12.0,
  EdgeInsets padding =
      const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: buttonColor,
      padding: padding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      elevation: 2,
    ),
    child: Text(
      text,
      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    ),
  );
}

Widget buildTextField({
  required String label,
  String? hintText,
  bool isPassword = false,
  IconData? icon,
  TextEditingController? controller,
}) {
  return TextField(
    obscureText: isPassword,
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: icon != null
          ? Icon(icon, color: ColorsFrave.primaryColorFitsole)
          : null,
      filled: true,
      fillColor: Colors.grey[200],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
