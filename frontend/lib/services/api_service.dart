import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/destination.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<List<City>> getCities() async {
    final url = Uri.parse('$baseUrl/cities');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        final List<dynamic> data = jsonData['data'];

        return data
            .map((item) => City.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal mengambil data kota: $e');
    }
  }

  static Future<List<Destination>> getDestinations() async {
    final url = Uri.parse('$baseUrl/destinations');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true) {
          final List<dynamic> data = jsonData['data'];

          return data
              .map((item) => Destination.fromJson(item as Map<String, dynamic>))
              .toList();
        }

        throw Exception(
          jsonData['message'] ?? 'Gagal mengambil data destinasi',
        );
      }

      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal mengambil data destinasi: $e');
    }
  }
}
