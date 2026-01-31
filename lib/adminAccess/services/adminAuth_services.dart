import 'dart:convert';
import 'package:fitsole_flutter/adminAccess/models/AdminUser.dart';
import 'package:fitsole_flutter/data/env/env.dart';
import 'package:fitsole_flutter/data/local_storage/secure_storage.dart';
import 'package:http/http.dart' as http;

class AdminAuthServices {
  // Create admin
  Future createAdmin({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${Environment.urlApi}/admin/signup'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userName': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse;
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw jsonResponse['message'];
    }
  }

  // Login admin
  Future<AdminUser> loginAdmin({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${Environment.urlApi}/admin/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userName': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['success'] == true) {
          await secureStorage.setAdminAuthToken(jsonResponse['data']['token']);
          return AdminUser.fromJson(jsonResponse['data']);
        } else {
          throw Exception('Invalid credentials');
        }
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw Exception(jsonResponse['message']);
    }
  }

  //Retrieve admin users
  Future<List<AdminUser>> getAdminUsers() async {
    final response = await http.get(
      Uri.parse('${Environment.urlApi}/admin/users'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        List<AdminUser> adminUsers = [];
        for (var user in jsonResponse['data']) {
          adminUsers.add(AdminUser.fromJson(user));
        }
        return adminUsers;
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw Exception(jsonResponse['message']);
    }
  }
}
