import 'dart:convert';
import 'package:fitsole_flutter/data/env/env.dart';
import 'package:fitsole_flutter/data/local_storage/secure_storage.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/domain/models/response/response_user.dart';
import 'package:fitsole_flutter/domain/models/response_default.dart';

import 'package:http/http.dart' as http;

class UserServices {
  Future<ResponseDefault> addNewUser(
      String username, String email, String password) async {
    print('username: $username, email: $email, password: $password');

    final response = await http.post(
      Uri.parse('${Environment.urlApi}/user/signup'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fullName': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        return ResponseDefault.fromJson(jsonResponse);
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);

      throw ResponseDefault.fromJson(jsonResponse).message;
    }
  }

  Future<ResponseDefault> verifyOTP(String otp, String email) async {
    final response = await http.post(
      Uri.parse('${Environment.urlApi}/user/verify-otp'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'otp': otp,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        return ResponseDefault.fromJson(jsonResponse);
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);

      throw ResponseDefault.fromJson(jsonResponse).message;
    }
  }

  Future<User> getUserById() async {
    final token = await secureStorage.readToken();
    if (token == null) {
      print('Token is missing');
      throw Exception('Token is missing');
    }

    final response = await http.get(
      Uri.parse('${Environment.urlApi}/user/get-user-by-id'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return ResponseUser.fromJson(jsonDecode(response.body)).user;
    } else {
      throw Exception('Failed to fetch user: ${response.reasonPhrase}');
    }
  }

  // Add to Cart
  Future<ResponseDefault> addToCart(
      int productId, int quantity, String size, String color) async {
    final token = await secureStorage.readToken();
    if (token == null) {
      throw Exception('Token is missing');
    }

    final response = await http.post(
      Uri.parse('${Environment.urlApi}/cart/add'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
        'size': size,
        'color': color,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);

        return ResponseDefault.fromJson(jsonResponse);
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw ResponseDefault.fromJson(jsonResponse).message;
    }
  }

  // Remove from Cart
  Future<ResponseDefault> removeFromCart(
      int productId, String size, String color) async {
    final token = await secureStorage.readToken();
    if (token == null) {
      throw Exception('Token is missing');
    }

    final response = await http.post(
      Uri.parse('${Environment.urlApi}/cart/remove'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_id': productId,
        'size': size,
        'color': color,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        return ResponseDefault.fromJson(jsonResponse);
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw ResponseDefault.fromJson(jsonResponse).message;
    }
  }

  // Get Cart Items
  Future<List<CartItem>> fetchCartItems() async {
    final token = await secureStorage.readToken();
    if (token == null) {
      throw Exception('Token is missing');
    }

    final response = await http.get(
      Uri.parse('${Environment.urlApi}/cart'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse = jsonDecode(response.body);
      List<CartItem> cartItems = jsonResponse.map((json) {
        return CartItem.fromJson(json);
      }).toList();
      return cartItems;
    } else {
      throw Exception('Failed to fetch cart items: ${response.reasonPhrase}');
    }
  }

  // Add to Wishlist
  Future<ResponseDefault> ToggleWishList(int productId) async {
    final token = await secureStorage.readToken();
    if (token == null) {
      throw Exception('Token is missing');
    }

    final response = await http.post(
      Uri.parse('${Environment.urlApi}/wishlist/toggle'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_id': productId,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonResponse = jsonDecode(response.body);
        return ResponseDefault.fromJson(jsonResponse);
      } catch (e) {
        print('Error parsing response: $e');
        throw Exception('Invalid JSON format');
      }
    } else {
      final jsonResponse = jsonDecode(response.body);
      throw ResponseDefault.fromJson(jsonResponse).message;
    }
  }

  // Get Wishlist Items
  Future<List<Product>> fetchWishlistItems() async {
    final token = await secureStorage.readToken();
    if (token == null) {
      throw Exception('Token is missing');
    }

    final response = await http.get(
      Uri.parse('${Environment.urlApi}/wishlist'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseBody = jsonDecode(response.body);
      if (responseBody.containsKey('products') &&
          responseBody['products'] is List) {
        List<dynamic> productJson = responseBody['products'];
        return productJson.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Key "products" not found or is not a List');
      }
    } else {
      throw Exception('Failed to load products');
    }
  }
}

final userServices = UserServices();
