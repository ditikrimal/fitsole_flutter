import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageFrave {
  // Store token for normal user
  Future<bool> setAuthToken(String token) async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();

    try {
      await secureStorage.setString('x-auth-token', token);
      // Read back the token to verify it's saved correctly
      final savedToken = await secureStorage.getString('x-auth-token');
      print('Saved token for user: $savedToken');
      return savedToken == token;
    } catch (e) {
      return false;
    }
  }

  // Read token for normal user
  Future<String?> readToken() async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();
    return await secureStorage.getString('x-auth-token');
  }

  // Delete token for normal user
  Future<void> deleteSecureStorage() async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();
    await secureStorage.setString('x-auth-token', '');
  }

  // ================== Admin Token Management ====================

  // Store token for admin
  Future<bool> setAdminAuthToken(String token) async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();

    try {
      await secureStorage.setString('x-admin-auth-token', token);
      // Read back the token to verify it's saved correctly
      final savedToken = await secureStorage.getString('x-admin-auth-token');
      print('Saved token for admin: $savedToken');
      return savedToken == token;
    } catch (e) {
      return false;
    }
  }

  // Read token for admin
  Future<String?> readAdminToken() async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();
    return await secureStorage.getString('x-admin-auth-token');
  }

  // Delete token for admin
  Future<void> deleteAdminSecureStorage() async {
    SharedPreferences secureStorage = await SharedPreferences.getInstance();
    await secureStorage.setString('x-admin-auth-token', '');
  }
}

final secureStorage = SecureStorageFrave();
