import 'package:fitsole_flutter/domain/models/Product.dart';

class PromoBanner {
  final Product product;

  PromoBanner({
    required this.product,
  });

  factory PromoBanner.fromJson(Map<String, dynamic> json) {
    return PromoBanner(
      product: Product.fromJson(json),
    );
  }
}
