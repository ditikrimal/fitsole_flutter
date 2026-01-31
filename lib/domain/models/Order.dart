class Order {
  final int orderId;
  final String orderDate;
  final double totalAmount;
  final String status;
  final List<OrderItem> orderItems;

  Order({
    required this.orderId,
    required this.orderDate,
    required this.totalAmount,
    required this.status,
    required this.orderItems,
  });

  // Factory constructor to create an Order object from JSON data
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'],
      orderDate: json['order_date'],
      totalAmount: _toDouble(json['total_amount']), // Convert to double safely
      status: json['status'],
      orderItems: List<OrderItem>.from(
        json['order_items'].map((item) => OrderItem.fromJson(item)),
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is int) {
      return value.toDouble(); // Convert integer to double
    } else if (value is double) {
      return value;
    } else {
      throw Exception(
          "Invalid type for price/total_amount"); // Handle unexpected types
    }
  }

  // Override toString() for better debugging
  @override
  String toString() {
    return 'Order(orderId: $orderId, orderDate: $orderDate, totalAmount: $totalAmount, status: $status, orderItems: $orderItems)';
  }
}

class OrderItem {
  final int productId;
  final String productName;
  final String productImageUrl;
  final int quantity;
  final double price;
  final String selectedSize;
  final String selectedColor;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.quantity,
    required this.price,
    required this.selectedSize,
    required this.selectedColor,
  });

  // Factory constructor to create an OrderItem object from JSON data
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'],
      productName: json['product_name'],
      productImageUrl: json['product_image_url'],
      quantity: json['quantity'],
      price: _toDouble(json['price']), // Convert to double safely
      selectedSize: json['selected_size'],
      selectedColor: json['selected_color'],
    );
  }

  static double _toDouble(dynamic value) {
    if (value is int) {
      return value.toDouble(); // Convert integer to double
    } else if (value is double) {
      return value;
    } else {
      throw Exception("Invalid type for price"); // Handle unexpected types
    }
  }

  // Override toString() for better debugging
  @override
  String toString() {
    return 'OrderItem(productId: $productId, productName: $productName, productImageUrl: $productImageUrl, quantity: $quantity, price: $price, selectedSize: $selectedSize, selectedColor: $selectedColor)';
  }
}
