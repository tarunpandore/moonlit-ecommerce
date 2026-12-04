import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/api_client.dart';
import '../models/user_profile.dart';

class AuthRepository {
  AuthRepository({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;
  Dio get _dio => _client.dio;

  Future<({UserProfile profile, List<AddressModel> addresses})?> restoreSession() async {
    final token = await _client.getAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      return await fetchMe();
    } catch (_) {
      await _client.clearTokens();
      return null;
    }
  }

  Future<({UserProfile profile, List<AddressModel> addresses})> fetchMe() async {
    final res = await _dio.get('/api/v1/users/me');
    final data = res.data as Map<String, dynamic>;
    final user = (data['user'] as Map<String, dynamic>?) ?? {};
    final profileMap = data['profile'] as Map<String, dynamic>?;
    final rawAddresses = data['addresses'] as List<dynamic>? ?? [];
    return (
      profile: UserProfile.fromApi(user: user, profile: profileMap),
      addresses: rawAddresses
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<({UserProfile profile, List<AddressModel> addresses})> signIn(
    String email,
    String password,
  ) async {
    final res = await _dio.post(
      '/api/v1/auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    final session = res.data['session'] as Map<String, dynamic>?;
    final accessToken = session?['access_token']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Login did not return an access token');
    }
    await _client.saveSessionTokens(
      accessToken: accessToken,
      refreshToken: session?['refresh_token']?.toString(),
    );
    return fetchMe();
  }

  Future<({UserProfile profile, List<AddressModel> addresses})?> signUp({
    required String email,
    required String password,
    String? username,
    String? phoneNumber,
  }) async {
    final res = await _dio.post(
      '/api/v1/auth/register',
      data: {
        'email': email.trim(),
        'password': password,
        if (username != null && username.trim().isNotEmpty) 'username': username.trim(),
        if (phoneNumber != null && phoneNumber.trim().isNotEmpty)
          'phoneNumber': phoneNumber.trim(),
      },
    );
    final session = res.data['session'] as Map<String, dynamic>?;
    final accessToken = session?['access_token']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }
    await _client.saveSessionTokens(
      accessToken: accessToken,
      refreshToken: session?['refresh_token']?.toString(),
    );
    return fetchMe();
  }

  static const _googleWebClientId =
      '663670352573-i63k5c17pkjlmijg58g8m3ogcb1n7sm8.apps.googleusercontent.com';

  Future<({UserProfile profile, List<AddressModel> addresses})?> signInWithGoogle() async {
    final googleSignIn = GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: _googleWebClientId,
    );
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google Sign-In did not return an ID token');
    }

    try {
      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: idToken,
        ),
      );
    } catch (_) {
      // Do not block backend sign-in if Firebase Auth is unavailable on a target.
    }

    final res = await _dio.post(
      '/api/v1/auth/google',
      data: {
        'idToken': idToken,
        if (googleAuth.accessToken != null) 'accessToken': googleAuth.accessToken,
      },
    );
    final session = res.data['session'] as Map<String, dynamic>?;
    final accessToken = session?['access_token']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Google login did not return a session token');
    }
    await _client.saveSessionTokens(
      accessToken: accessToken,
      refreshToken: session?['refresh_token']?.toString(),
    );
    return fetchMe();
  }

  Future<void> sendPasswordReset(String email) async {
    await _dio.post('/api/v1/auth/forgot-password', data: {'email': email.trim()});
  }

  Future<UserProfile> updateProfile({String? username, String? phoneNumber}) async {
    await _dio.patch(
      '/api/v1/users/me',
      data: {
        if (username != null) 'username': username.trim(),
        if (phoneNumber != null) 'phoneNumber': phoneNumber.trim(),
      },
    );
    final me = await fetchMe();
    return me.profile;
  }

  Future<AddressModel> addAddress({
    required String label,
    required String line1,
    required String city,
    required String state,
    required String postalCode,
    bool isDefault = true,
  }) async {
    final res = await _dio.post(
      '/api/v1/users/me/addresses',
      data: {
        'label': label.trim(),
        'line1': line1.trim(),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'isDefault': isDefault,
      },
    );
    return AddressModel.fromJson(res.data['address'] as Map<String, dynamic>);
  }

  Future<void> signOut() async {
    try {
      await _dio.post('/api/v1/auth/logout');
    } catch (_) {
      // Ignore network errors when clearing local session
    }
    try {
      await GoogleSignIn().signOut();
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await _client.clearTokens();
  }
}
