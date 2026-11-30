import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';

  // Simpan token setelah login atau register
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Ambil token ketika dibutuhkan
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Hapus token ketika logout
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // Periksa apakah pengguna memiliki token
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
