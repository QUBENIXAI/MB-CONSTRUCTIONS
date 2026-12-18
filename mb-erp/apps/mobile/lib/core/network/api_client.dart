import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class ApiClient {
  ApiClient({Dio? dio, FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                headers: {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: 'access_token', value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: 'refresh_token', value: refreshToken);
    }
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  Future<Map<String, dynamic>> requestOtp(String phone) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/otp/request', data: {'phone': phone});
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String code,
    required String deviceId,
    String? deviceModel,
    String? appVersion,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/otp/verify', data: {
      'phone': phone,
      'code': code,
      'deviceId': deviceId,
      'deviceModel': deviceModel,
      'appVersion': appVersion,
    });
    final data = res.data ?? {};
    if (data['accessToken'] is String) {
      await saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String?,
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> loginAdmin({required String email, required String password}) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> verifyMfa({required String mfaToken, required String totp}) async {
    final res = await _dio.post<Map<String, dynamic>>('/auth/mfa', data: {
      'mfaToken': mfaToken,
      'totp': totp,
    });
    final data = res.data ?? {};
    if (data['accessToken'] is String) {
      await saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String?,
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> getMediaUploadUrl({
    required String id,
    required String kind,
    required String mime,
    required int bytes,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>('/media/upload-url', data: {
      'id': id,
      'kind': kind,
      'mime': mime,
      'bytes': bytes,
    });
    return res.data ?? {};
  }

  Future<void> uploadFileToPresignedUrl(String url, File file, String mime) async {
    final bytes = await file.readAsBytes();
    await Dio().put<void>(
      url,
      data: Stream.fromIterable([bytes]),
      options: Options(headers: {
        'Content-Type': mime,
        'Content-Length': bytes.length,
      }),
    );
  }

  Future<void> completeMedia({
    required String id,
    required String sha256,
    required DateTime capturedAt,
    required bool isMock,
    double? lat,
    double? lng,
    double? accuracyM,
  }) async {
    await _dio.post<void>('/media/$id/complete', data: {
      'sha256': sha256,
      'lat': lat,
      'lng': lng,
      'accuracyM': accuracyM,
      'capturedAt': capturedAt.toUtc().toIso8601String(),
      'isMock': isMock,
    });
  }

  Future<Map<String, dynamic>> syncPush(List<Map<String, dynamic>> items) async {
    final res = await _dio.post<Map<String, dynamic>>('/sync/push', data: {'items': items});
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> syncPull(String? cursor) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/sync/pull',
      queryParameters: cursor != null ? {'cursor': cursor} : null,
    );
    return res.data ?? {};
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
