import 'dart:convert';
import 'package:fitsole_flutter/data/env/env.dart';
import 'package:fitsole_flutter/data/local_storage/secure_storage.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';
import 'package:fitsole_flutter/domain/models/ShippingInformation.dart';
import 'package:fitsole_flutter/domain/models/order.dart';
import 'package:http/http.dart' as http;

class CheckoutServices {
  Future<void> saveShippingInfo(ShippingInformation userShipInfo) async {
    try {
      print(
          "User Shipping Information: ${userShipInfo.fullName}, ${userShipInfo.address}, ${userShipInfo.cityId}, ${userShipInfo.districtId}, ${userShipInfo.provinceId}, ${userShipInfo.postalCode}, ${userShipInfo.phoneNumber}");

      final token = await secureStorage.readToken();

      final response = await http.post(
        Uri.parse('${Environment.urlApi}/shipping/add'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'id': userShipInfo.id,
          'full_name': userShipInfo.fullName,
          'address': userShipInfo.address,
          'city_id': userShipInfo.cityId,
          'district_id': userShipInfo.districtId, // Added district_id
          'province_id': userShipInfo.provinceId, // Added province_id
          'postal_code': userShipInfo.postalCode,
          'phone_number': userShipInfo.phoneNumber,
        }),
      );

      if (response.statusCode == 200) {
        print('Shipping information saved successfully.');
      } else {
        print(
            'Failed to save shipping information. Status code: ${response.statusCode}');
        throw Exception('Failed to save shipping information');
      }
    } catch (e) {
      print('Exception occurred while saving shipping information: $e');
      throw Exception('Failed to save shipping information');
    }
  }

  Future<List<ShippingInformation>> getShippingInfo(int userId) async {
    try {
      print('Fetching shipping information for user ID: $userId');
      final token = await secureStorage.readToken();

      final response = await http.get(
        Uri.parse('${Environment.urlApi}/shipping-info/$userId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseBody = jsonDecode(response.body);
        return responseBody
            .map((json) => ShippingInformation.fromJson(json))
            .toList();
      } else {
        print(
            'Failed to fetch shipping information. Status code: ${response.statusCode}');
        throw Exception('Failed to fetch shipping information');
      }
    } catch (e) {
      print('Exception occurred while fetching shipping information: $e');
      throw Exception('Failed to fetch shipping information');
    }
  }

  Future<void> removeShippingInfo(int id) async {
    try {
      print('Removing shipping information with ID: $id');
      final token = await secureStorage.readToken();

      final response = await http.delete(
        Uri.parse('${Environment.urlApi}/shipping/remove/$id'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
      );

      if (response.statusCode == 200) {
        print('Shipping information removed');
      } else {
        print('Shipping information not removed error response');
      }
    } catch (e) {
      print('Exception occurred while removing shipping information: $e');
      throw Exception('Failed to remove shipping information');
    }
  } // Method to place an order

  Future<void> placeOrder({
    required List<CartItem> cartItems,
    required double totalAmount,
    required int addressId,
    required String paymentMethod,
  }) async {
    final token = await secureStorage.readToken();

    try {
      final url = Uri.parse(
          '${Environment.urlApi}/checkout/place-orders'); // API endpoint for placing orders
      print('Placing order with total amount: $totalAmount');
      // Create the order payload to be sent to the server
      final orderPayload = {
        "user_id": 1, // You should replace this with the actual user ID
        "address_id": addressId,
        "total_amount": totalAmount,
        "payment_method": paymentMethod,
        "cart_items": cartItems.map((item) {
          return {
            "product_id": item.product.id,
            "product_name": item.product.name,
            "quantity": item.quantity,
            "price": item.product.price,
            "selected_size": item.selectedSize,
            "selected_color": item.selectedColor,
          };
        }).toList(),
      };

      // Make the POST request to the server to place the order
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(orderPayload),
      );

      // Check if the response is successful
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['resp']) {
          // Handle success response
          print('Order placed successfully!');
        } else {
          throw Exception('Failed to place order: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Failed to place order: ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception('Failed to place order: $e');
    }
  }

  Future<List<Order>> getOrders(int userId) async {
    try {
      final token = await secureStorage.readToken();

      final response = await http.get(
        Uri.parse(
            '${Environment.urlApi}/orders/$userId'), // Updated API endpoint
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('Fetching orders for user ID: $userId');
        final List<dynamic> responseBody = jsonDecode(response.body);
        print(responseBody.map((json) => Order.fromJson(json)).toList());
        return responseBody.map((json) => Order.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch orders');
      }
    } catch (e) {
      throw Exception('Failed to fetch orders: $e');
    }
  }
}
