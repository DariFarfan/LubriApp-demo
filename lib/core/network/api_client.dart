// Stub — not used in mock mode. Real API calls are replaced with mock data.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/secure_storage.dart';

// Kept so existing imports don't break; never actually called.
final dioProvider = Provider<Never>((ref) => throw UnimplementedError('Mock mode'));

class SessionExpiredException implements Exception {
  const SessionExpiredException();
}
