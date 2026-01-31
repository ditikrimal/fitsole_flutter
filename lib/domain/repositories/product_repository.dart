import 'package:fitsole_flutter/data/env/env.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProductRepository {
  ProductRepository();

  // Fetch products with pagination
  Future<List<Product>> fetchAllProducts({int page = 1, int limit = 10}) async {
    final response = await http.get(
      Uri.parse('${Environment.urlApi}/api/products?page=$page&limit=$limit'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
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

  // Search products by query
  Future<List<Product>> searchProducts(String query) async {
    final response = await http.get(
      Uri.parse('${Environment.urlApi}/api/products/search?q=$query'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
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
    } else if (response.statusCode == 400) {
      throw Exception('Bad Request');
    } else {
      throw Exception('Failed to search products');
    }
  }

  // Fetch products by brand
  Future<List<Product>> fetchProductsByBrands(String brand) async {
    final response = await http.get(
      Uri.parse('${Environment.urlApi}/api/products/brand?b=$brand'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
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
      throw Exception('Failed to load products by brand');
    }
  }

  // Add a new product
  Future<String> addProduct(Product product) async {
    print(product.toJson());
    final response = await http.post(
      Uri.parse('${Environment.urlApi}/api/admin/add/products'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw ('Failed to add product');
    }
  }

  // Update a product
  Future<String> updateProduct(int id, Product product) async {
    final response = await http.put(
      Uri.parse('${Environment.urlApi}/api/admin/update/products/$id'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw ('Failed to update product');
    }
  }

  // Delete a product
  Future<String> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('${Environment.urlApi}/api/admin/delete/products/$id'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw ('Failed to delete product');
    }
  }
}
