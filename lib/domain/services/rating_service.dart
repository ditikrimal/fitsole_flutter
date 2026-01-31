import 'dart:async';
import 'dart:convert';
import 'package:fitsole_flutter/data/env/env.dart';
import 'package:http/http.dart' as http;

class ReviewService {
  Future<String?> authToken;

  ReviewService(this.authToken);

  Future<void> submitReview({
    required String productId,
    required double rating,
    required String reviewText,
  }) async {
    final token = await authToken; // Await the Future to get the actual token

    final response = await http.post(
      Uri.parse('${Environment.urlApi}/api/products/$productId/reviews'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // Pass the actual token
      },
      body: jsonEncode({
        'rating': rating,
        'review': reviewText,
        // 'userId': userId, // Omit this from the body since the backend gets it from the token
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to submit review');
    }
  }
}
