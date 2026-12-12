import 'dart:async';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/realtime_service.dart';
import '../../core/network/token_storage.dart';
import '../../core/utils/validators.dart';
import '../mock/mock_users.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  Future<AppUser> login({required String identifier, required String password});
  Future<AppUser> register(RegisterRequest request);
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository._();

  static final ApiAuthRepository instance = ApiAuthRepository._();

  final ApiClient _api = ApiClient.instance;
  final TokenStorage _storage = TokenStorage.instance;

  String _normalizeIdentifier(String raw) {
    final String trimmed = raw.trim();
    if (Validators.isEmail(trimmed)) return trimmed.toLowerCase();
    return Validators.normalizePhone(trimmed);
  }

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final res = await _api
          .post(
            '/auth/login',
            data: <String, dynamic>{
              'identifier': _normalizeIdentifier(identifier),
              'password': password,
            },
          )
          .timeout(const Duration(seconds: 15));
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      final String accessToken = data['access_token'] as String? ?? '';
      final String refreshToken = data['refresh_token'] as String? ?? '';
      final Map<String, dynamic> userMap =
          Map<String, dynamic>.from(data['user'] as Map);
      final AppUser user = AppUser.fromJson(userMap);
      await _storage.saveSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        user: user,
      );
      unawaited(RealtimeService.instance.connect().catchError((_) {}));
      return user;
    } on TimeoutException {
      throw const AuthException(
        'Login timed out. Please check that the backend server is running.',
        code: 'TIMEOUT',
      );
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }

  @override
  Future<AppUser> register(RegisterRequest request) async {
    final RegisterResult res = await registerWithOtp(request);
    return AppUser(
      id: res.userId.toString(),
      fullName: request.fullName.trim(),
      email: request.email.trim().toLowerCase(),
      phone: _normalizeIdentifier(request.phone),
      role: res.role,
      isVerified: false,
    );
  }

  Future<RegisterResult> registerWithOtp(RegisterRequest request) async {
    try {
      final String phone = request.phone.trim().isNotEmpty
          ? _normalizeIdentifier(request.phone)
          : '';
      final String email = request.email.trim().toLowerCase();

      final res = await _api.post(
        '/auth/register',
        data: <String, dynamic>{
          'role': request.role == UserRole.provider ? 'provider' : 'customer',
          'full_name': request.fullName.trim(),
          if (phone.isNotEmpty) 'phone': phone,
          if (email.isNotEmpty) 'email': email,
          'password': request.password,
        },
      );
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      final String roleStr = (data['u_role'] as String? ?? 'customer').toLowerCase();
      return RegisterResult(
        userId: (data['u_id'] as num).toInt(),
        role: roleStr == 'provider' ? UserRole.provider : UserRole.customer,
        otpTarget: (data['otp_target'] as String?) ?? (phone.isNotEmpty ? phone : email),
        resendAfterSeconds: (data['resend_after_seconds'] as num?)?.toInt() ?? 45,
        otpChannel: data['otp_channel'] as String?,
        otpDestination: data['otp_destination'] as String?,
      );
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    }
  }

  Future<AppUser?> verifyOtp({
    required String target,
    required String code,
    String purpose = 'verify_account',
  }) async {
    try {
      final res = await _api.post(
        '/auth/otp/verify',
        data: <String, dynamic>{
          'target': _normalizeIdentifier(target),
          'code': code.trim(),
          'purpose': purpose,
        },
      );
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      if (purpose == 'reset_password') return null;

      final String accessToken = data['access_token'] as String? ?? '';
      final String refreshToken = data['refresh_token'] as String? ?? '';
      final Map<String, dynamic> userMap =
          Map<String, dynamic>.from(data['user'] as Map);
      final AppUser user = AppUser.fromJson(userMap);
      await _storage.saveSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        user: user,
      );
      await RealtimeService.instance.connect();
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    }
  }

  Future<int> resendOtp({
    required String target,
    String purpose = 'verify_account',
  }) async {
    try {
      final res = await _api.post(
        '/auth/otp/resend',
        data: <String, dynamic>{
          'target': _normalizeIdentifier(target),
          'purpose': purpose,
        },
      );
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      return (data['resend_after_seconds'] as num?)?.toInt() ?? 45;
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    }
  }

  Future<int> forgotPassword(String identifier) async {
    try {
      final res = await _api.post(
        '/auth/password/forgot',
        data: <String, dynamic>{
          'identifier': _normalizeIdentifier(identifier),
        },
      );
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      return (data['resend_after_seconds'] as num?)?.toInt() ?? 45;
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    }
  }

  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _api.post(
        '/auth/password/reset',
        data: <String, dynamic>{
          'identifier': _normalizeIdentifier(identifier),
          'code': code.trim(),
          'new_password': newPassword,
        },
      );
    } on ApiException catch (e) {
      throw AuthException(e.message, code: e.code);
    }
  }

  Future<AppUser?> restoreSession() async {
    final String? token = await _storage.getAccessToken();
    final String? refresh = await _storage.getRefreshToken();
    if ((token == null || token.isEmpty) && (refresh == null || refresh.isEmpty)) {
      return null;
    }
    try {
      final res = await _api.get('/users/me');
      final Map<String, dynamic> data = ApiClient.extractMap(res);
      if (data.isEmpty) return null;
      final AppUser user = AppUser.fromJson(data);
      await _storage.saveUser(user);
      await RealtimeService.instance.connect();
      return user;
    } catch (_) {
      return _storage.getSavedUser();
    }
  }

  Future<void> logout() async {
    final String? refresh = await _storage.getRefreshToken();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _api.post(
          '/auth/logout',
          data: <String, dynamic>{'refresh_token': refresh},
        );
      } catch (_) {
        // Proceed with local cleanup even if network fails.
      }
    }
    RealtimeService.instance.disconnect();
    await _storage.clearSession();
  }
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository._();

  static final MockAuthRepository instance = MockAuthRepository._();

  static const Duration _fakeDelay = Duration(milliseconds: 700);

  final List<MockAccount> _accounts = List<MockAccount>.of(mockAccounts);

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(_fakeDelay);
    final String id = identifier.trim().toLowerCase();

    for (final MockAccount account in _accounts) {
      final bool matches =
          account.user.email.toLowerCase() == id || account.user.phone == id;
      if (matches && account.password == password) return account.user;
    }
    throw const AuthException('Incorrect email/phone or password');
  }

  @override
  Future<AppUser> register(RegisterRequest request) async {
    await Future<void>.delayed(_fakeDelay);
    final String email = request.email.trim().toLowerCase();
    final String phone = request.phone.trim();

    final bool exists = _accounts.any(
      (MockAccount a) =>
          a.user.email.toLowerCase() == email || a.user.phone == phone,
    );
    if (exists) {
      throw const AuthException(
        'An account with this email or phone already exists',
      );
    }

    final AppUser user = AppUser(
      id: 'u${_accounts.length + 1}',
      fullName: request.fullName.trim(),
      email: email,
      phone: phone,
      role: request.role,
      isVerified: request.role == UserRole.customer ||
          request.hasLiveVerification,
      nationalId: request.nationalId,
    );
    _accounts.add(MockAccount(user: user, password: request.password));
    return user;
  }
}
