class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final double discountPercentage;
  final String imageUrl;
  final String category;
  final String brand;
  final DateTime createdAt;
  final int quantity;
  final int quantitySold;
  final List<String> colors;
  final List<String> sizes;
  final double averageRating;
  final int numberOfRatings;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.imageUrl,
    required this.category,
    required this.brand,
    required this.createdAt,
    required this.quantity,
    required this.quantitySold,
    required this.colors,
    required this.sizes,
    required this.averageRating,
    required this.numberOfRatings,
    required this.reviews,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      discountPercentage: (json['discount_percentage'] ?? 0.0).toDouble(),
      imageUrl: json['image_url'],
      category: json['category'] ?? '',
      brand: json['brand'] ?? '',
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      quantity: json['quantity'] ?? 0,
      quantitySold: json['quantity_sold'] ?? 0,
      colors: List<String>.from(json['colors'] ?? []),
      sizes: List<String>.from(json['sizes'] ?? []),
      averageRating:
          double.tryParse(json['average_rating']?.toString() ?? '0.0') ?? 0.0,
      numberOfRatings: json['number_of_ratings'] ?? 0,
      reviews: (json['reviews'] as List? ?? [])
          .map((reviewJson) => Review.fromJson(reviewJson))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_percentage': discountPercentage,
      'image_url': imageUrl,
      'category': category,
      'brand': brand,
      'createdAt': createdAt.toIso8601String(),
      'quantity': quantity,
      'quantity_sold': quantitySold,
      'colors': colors,
      'sizes': sizes,
      'average_rating': averageRating,
      'number_of_ratings': numberOfRatings,
      'reviews': reviews.map((review) => review.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, description: $description, price: $price, discountPercentage: $discountPercentage, imageUrl: $imageUrl, category: $category, brand: $brand, createdAt: $createdAt, quantiti: $quantity, quantitySold: $quantitySold, colors: $colors, sizes: $sizes, averageRating: $averageRating, numberOfRatings: $numberOfRatings, reviews: $reviews)';
  }
}

class Review {
  final int userId;
  final int rating;
  final String review;
  final DateTime createdAt;
  final String userName;

  Review({
    required this.userId,
    required this.rating,
    required this.review,
    required this.createdAt,
    required this.userName,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      userId: json['userId'] ?? 0,
      rating: json['rating'] ?? 0,
      review: json['review'] ?? '',
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      userName: json['userName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'rating': rating,
      'review': review,
      'createdAt': createdAt.toIso8601String(),
      'userName': userName,
    };
  }

  @override
  String toString() {
    return 'Review(userId: $userId, rating: $rating, review: $review, createdAt: $createdAt, userName: $userName)';
  }
}
