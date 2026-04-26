import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/mock/mock_data.dart';
import '../../core/models/client_user.dart';

class AuthState {
  const AuthState({this.isAuthenticated = false, this.user});
  final bool isAuthenticated;
  final ClientUser? user;
}

// ─── OTP request results ──────────────────────────────────────────────────────

sealed class OtpRequestResult {
  const OtpRequestResult();
}

class OtpRequestSuccess extends OtpRequestResult {
  const OtpRequestSuccess();
}

class OtpRequestEmailNotFound extends OtpRequestResult {
  const OtpRequestEmailNotFound();
}

class OtpRequestRateLimited extends OtpRequestResult {
  const OtpRequestRateLimited(this.retryAfter);
  final int retryAfter;
}

class OtpRequestError extends OtpRequestResult {
  const OtpRequestError();
}

// ─── OTP verify results ───────────────────────────────────────────────────────

sealed class OtpVerifyResult {
  const OtpVerifyResult();
}

class OtpVerifySuccess extends OtpVerifyResult {
  const OtpVerifySuccess();
}

class OtpVerifyInvalid extends OtpVerifyResult {
  const OtpVerifyInvalid();
}

class OtpVerifyExpired extends OtpVerifyResult {
  const OtpVerifyExpired();
}

class OtpVerifyTooManyAttempts extends OtpVerifyResult {
  const OtpVerifyTooManyAttempts(this.retryAfter);
  final int retryAfter;
}

class OtpVerifyError extends OtpVerifyResult {
  const OtpVerifyError();
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    return const AuthState(isAuthenticated: false);
  }

  Future<OtpRequestResult> requestOtp(String email) async {
    await Future.delayed(const Duration(milliseconds: 700));
    return const OtpRequestSuccess();
  }

  Future<OtpVerifyResult> verifyOtp(String email, String otp) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (otp.length != 6) return const OtpVerifyInvalid();
    state = AsyncData(AuthState(
      isAuthenticated: true,
      user: mockUser.copyWith(email: email),
    ));
    return const OtpVerifySuccess();
  }

  Future<void> logout() async {
    state = const AsyncData(AuthState(isAuthenticated: false));
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
