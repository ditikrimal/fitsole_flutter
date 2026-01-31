import 'package:fitsole_flutter/data/env/env.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LocationServices {
  Future<List<dynamic>> fetchProvinces() async {
    try {
      final response =
          await http.get(Uri.parse('${Environment.urlApi}/provinces'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load provinces');
      }
    } catch (e) {
      print("Error fetching provinces: $e");
      return [];
    }
  }

  Future<List<dynamic>> fetchDistricts(String provinceId) async {
    try {
      final response = await http.get(
          Uri.parse('${Environment.urlApi}/districts?province_id=$provinceId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load districts');
      }
    } catch (e) {
      print("Error fetching districts: $e");
      return [];
    }
  }

  Future<List<dynamic>> fetchCities(String districtId) async {
    try {
      final response = await http.get(
          Uri.parse('${Environment.urlApi}/cities?district_id=$districtId'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load cities');
      }
    } catch (e) {
      print("Error fetching cities: $e");
      return [];
    }
  }
}
