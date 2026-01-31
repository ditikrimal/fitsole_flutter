class Brand {
  final String brand; // Keeping it as 'brand'

  Brand({required this.brand});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      brand: json[
          'brand'], // Assuming 'brand' key in JSON corresponds to the brand's name
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
    };
  }

  @override
  String toString() {
    return brand;
  }
}
