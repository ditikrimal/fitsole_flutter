class ShippingInformation {
  final int? id;
  final int userId;
  final String fullName;
  final String address;
  final int cityId;
  final String cityName; // New field for city name
  final int districtId;
  final String districtName; // New field for district name
  final int provinceId;
  final String provinceName; // New field for province name
  final String postalCode;
  final String phoneNumber;

  ShippingInformation({
    this.id,
    required this.userId,
    required this.fullName,
    required this.address,
    required this.cityId,
    required this.cityName,
    required this.districtId,
    required this.districtName,
    required this.provinceId,
    required this.provinceName,
    required this.postalCode,
    required this.phoneNumber,
  });

  factory ShippingInformation.fromJson(Map<String, dynamic> json) {
    return ShippingInformation(
      id: json['id'],
      userId: json['user_id'],
      fullName: json['full_name'],
      address: json['address'],
      cityId: json['city_id'],
      cityName: json['city_name'], // Assuming API now provides city name
      districtId: json['district_id'],
      districtName:
          json['district_name'], // Assuming API now provides district name
      provinceId: json['province_id'],
      provinceName:
          json['province_name'], // Assuming API now provides province name
      postalCode: json['postal_code'],
      phoneNumber: json['phone_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'address': address,
      'city_id': cityId,
      'city_name': cityName, // Ensure this aligns with your API structure
      'district_id': districtId,
      'district_name':
          districtName, // Ensure this aligns with your API structure
      'province_id': provinceId,
      'province_name':
          provinceName, // Ensure this aligns with your API structure
      'postal_code': postalCode,
      'phone_number': phoneNumber,
    };
  }
}
