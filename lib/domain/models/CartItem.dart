import 'package:fitsole_flutter/domain/models/Product.dart';

class CartItem {
  final Product product;
  final String selectedColor;
  final String selectedSize;
  final int quantity;

  CartItem({
    required this.product,
    required this.selectedColor,
    required this.selectedSize,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product']),
      selectedColor:
          json['selectedColor'] ?? '', // Handle null or missing color
      selectedSize: json['selectedSize'] ?? '', // Handle null or missing size
      quantity: (json['quantity'] ?? 0) as int, // Ensure quantity is a number
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'selected_color': selectedColor,
      'selected_size': selectedSize,
      'quantity': quantity,
    };
  }
}
