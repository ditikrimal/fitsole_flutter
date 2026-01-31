class ShoeCategory {
  final String? shoecategory;
  final String? imageUrl;

  ShoeCategory({required this.shoecategory, required this.imageUrl});

  factory ShoeCategory.fromJson(Map<String, dynamic> json) {
    return ShoeCategory(
      shoecategory: json['shoecategory'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shoecategory': shoecategory,
      'imageUrl': imageUrl,
    };
  }

  @override
  String toString() {
    return '$shoecategory - $imageUrl';
  }
}
