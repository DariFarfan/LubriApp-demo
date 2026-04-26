import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_user.dart';

final secureStorageProvider = Provider<SecureStorage>((ref) => SecureStorage());

// Stub storage — mock mode uses no real tokens or caching.
class SecureStorage {
  Future<String?> getAccessToken() async => 'mock-token';
  Future<String?> getRefreshToken() async => 'mock-refresh-token';
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {}
  Future<void> saveAccessToken(String token) async {}
  Future<void> saveUser(ClientUser user) async {}
  Future<ClientUser?> getUser() async => null;

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> cacheOrders(String statusKey, List<Map<String, dynamic>> orders) async {}

  Future<({List<Map<String, dynamic>> orders, DateTime cachedAt})?> getCachedOrders(
    String statusKey,
  ) async => null;
}
