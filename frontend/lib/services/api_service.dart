import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/destination.dart';
import '../models/recommendation.dart';
import '../models/user.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // ==========================================
  // AUTHENTICATION
  // ==========================================

  // REGISTER
  static Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      final response = await http
          .post(
            url,
            headers: {'Accept': 'application/json'},
            body: {
              'name': name,
              'email': email,
              'password': password,
              'password_confirmation': passwordConfirmation,
            },
          )
          .timeout(const Duration(seconds: 15));

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        await AuthService.saveToken(jsonData['token']);

        return User.fromJson(jsonData['user'] as Map<String, dynamic>);
      }

      throw Exception(jsonData['message'] ?? 'Registrasi gagal.');
    } catch (e) {
      throw Exception('Gagal melakukan registrasi: $e');
    }
  }

  // LOGIN
  static Future<User> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      final response = await http
          .post(
            url,
            headers: {'Accept': 'application/json'},
            body: {'email': email, 'password': password},
          )
          .timeout(const Duration(seconds: 15));

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await AuthService.saveToken(jsonData['token']);

        return User.fromJson(jsonData['user'] as Map<String, dynamic>);
      }

      throw Exception(jsonData['message'] ?? 'Login gagal.');
    } catch (e) {
      throw Exception('Gagal melakukan login: $e');
    }
  }

  // GET PROFILE
  static Future<User> getProfile() async {
    final url = Uri.parse('$baseUrl/profile');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return User.fromJson(jsonData['user'] as Map<String, dynamic>);
      }

      if (response.statusCode == 401) {
        await AuthService.deleteToken();
      }

      throw Exception(jsonData['message'] ?? 'Gagal mengambil profil.');
    } catch (e) {
      throw Exception('Gagal mengambil profil pengguna: $e');
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    final url = Uri.parse('$baseUrl/logout');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        await AuthService.deleteToken();
        return;
      }

      if (response.statusCode == 401) {
        await AuthService.deleteToken();
      }

      final jsonData = jsonDecode(response.body);

      throw Exception(jsonData['message'] ?? 'Logout gagal.');
    } catch (e) {
      throw Exception('Gagal melakukan logout: $e');
    }
  }

  // ==========================================
  // CITY
  // ==========================================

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

  // ==========================================
  // DESTINATIONS
  // ==========================================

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

  // ==========================================
  // RECOMMENDATIONS
  // ==========================================

  static Future<List<Recommendation>> getRecommendations({
    required String regionName,
    required List<String> selectedCategories,
    required int maxBudget,
    required String durationLevel,
    int resultCount = 5,
  }) async {
    final url = Uri.parse('$baseUrl/recommendations');

    // Konversi level budget ke format yang diminta Laravel
    final String budgetLevel = switch (maxBudget) {
      130000 => 'hemat',
      180000 => 'standar',
      250000 => 'fleksibel',
      _ => throw Exception('Budget tidak valid: $maxBudget'),
    };

    // Konversi durasi ke jumlah hari
    final int durationDays = switch (durationLevel) {
      'Short' => 1,
      'Medium' => 2,
      'Long' => 3,
      _ => throw Exception('Durasi tidak valid: $durationLevel'),
    };

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'region_name': regionName,
              'selected_categories': selectedCategories,
              'budget_level': budgetLevel,
              'duration_days': durationDays,
              'result_count': resultCount,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonData['success'] == true) {
        return [Recommendation.fromJson(jsonData)];
      }

      throw Exception(jsonData['message'] ?? 'Gagal mendapatkan rekomendasi.');
    } catch (e) {
      throw Exception('Gagal mengambil rekomendasi: $e');
    }
  }

  // ==========================================
  // FAVORITES
  // ==========================================

  // GET FAVORITES
  static Future<List<Destination>> getFavorites() async {
    final url = Uri.parse('$baseUrl/favorites');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 200 && jsonData['success'] == true) {
      final List<dynamic> data = jsonData['data'];

      return data.map((item) {
        return Destination.fromJson(
          Map<String, dynamic>.from(item['destination']),
        );
      }).toList();
    }

    throw Exception(jsonData['message'] ?? 'Gagal mengambil favorite.');
  }

  // ADD FAVORITE
  static Future<void> addFavorite(int destinationId) async {
    final url = Uri.parse('$baseUrl/favorites');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'destination_id': destinationId}),
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 201 && jsonData['success'] == true) {
      return;
    }

    throw Exception(jsonData['message'] ?? 'Gagal menyimpan favorite.');
  }

  // REMOVE FAVORITE
  static Future<void> removeFavorite(int destinationId) async {
    final url = Uri.parse('$baseUrl/favorites/$destinationId');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.delete(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 200 && jsonData['success'] == true) {
      return;
    }

    throw Exception(jsonData['message'] ?? 'Gagal menghapus favorite.');
  }

  // ==========================================
  // SAVED TRIPS
  // ==========================================

  // GET SAVED TRIPS
  static Future<List<Map<String, dynamic>>> getSavedTrips() async {
    final url = Uri.parse('$baseUrl/saved-trips');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonData['data'];

      return data.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception(
      jsonData['message'] ?? 'Gagal mengambil perjalanan tersimpan.',
    );
  }

  // SAVE COMPLETE RECOMMENDATION
  static Future<Map<String, dynamic>> saveTrip({
    required String tripName,
    required String cityName,
    required String budgetLevel,
    required int durationDays,
    required List<String> selectedCategories,
    required List<Map<String, dynamic>> itinerary,
  }) async {
    final url = Uri.parse('$baseUrl/saved-trips');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'trip_name': tripName,
        'city_name': cityName,
        'budget_level': budgetLevel,
        'duration_days': durationDays,
        'selected_categories': selectedCategories,
        'itinerary': itinerary,
      }),
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonData['data']);
    }

    throw Exception(jsonData['message'] ?? 'Gagal menyimpan perjalanan.');
  }

  // GET SAVED TRIP DETAIL
  static Future<Map<String, dynamic>> getSavedTripDetail(int tripId) async {
    final url = Uri.parse('$baseUrl/saved-trips/$tripId');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonData['data']);
    }

    throw Exception(
      jsonData['message'] ?? 'Gagal mengambil detail perjalanan.',
    );
  }

  // DELETE SAVED TRIP
  static Future<void> deleteSavedTrip(int tripId) async {
    final url = Uri.parse('$baseUrl/saved-trips/$tripId');
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token autentikasi tidak ditemukan.');
    }

    final response = await http.delete(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final jsonData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return;
    }

    throw Exception(
      jsonData['message'] ?? 'Gagal menghapus perjalanan tersimpan.',
    );
  }
}
