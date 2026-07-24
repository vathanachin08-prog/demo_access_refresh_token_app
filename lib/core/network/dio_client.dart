import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../constants/constant_uri.dart';
import '../../data/local/token_store_local.dart';
import '../../models/login/LoginResponse.dart';
import '../../models/login/RefreshTokenRequest.dart';
import '../../routes/app_routes.dart';

class DioClient {
  DioClient._internal() {
    _dio = _build();
  }

  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio _dio;
  Dio get dio => _dio;

  final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: ConstantUri.baseUri,
      headers: {"Content-Type": "application/json"},
    ),
  );

  Completer<String?>? _refreshCompleter;

  Dio _build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ConstantUri.baseUri,
        headers: {"Content-Type": "application/json"},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = TokenStoreLocal.getAccessToken();
          if (token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          final statusCode = error.response?.statusCode;
          final isRefreshCall =
          error.requestOptions.path.contains(ConstantUri.refreshTokenPath);

          if (statusCode == 401 && !isRefreshCall) {
            final newAccessToken = await _refreshAccessToken();
            if (newAccessToken != null) {
              try {
                final retryOptions = error.requestOptions;
                retryOptions.headers["Authorization"] =
                "Bearer $newAccessToken";
                final retryResponse = await dio.fetch(retryOptions);
                return handler.resolve(retryResponse);
              } catch (e) {
                return handler.next(error);
              }
            }
            _forceLogout();
          }

          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = TokenStoreLocal.getRefreshToken();
      if (refreshToken.isEmpty) {
        _refreshCompleter!.complete(null);
        return null;
      }

      final response = await _refreshDio.post(
        ConstantUri.refreshTokenPath,
        data: RefreshTokenRequest(refreshToken: refreshToken).toJson(),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        if (loginResponse.accessToken != null) {
          TokenStoreLocal.setAccessToken(loginResponse.accessToken!);
          TokenStoreLocal.setRefreshToken(
            loginResponse.refreshToken ?? refreshToken,
          );
          _refreshCompleter!.complete(loginResponse.accessToken);
          return loginResponse.accessToken;
        }
      }

      _refreshCompleter!.complete(null);
      return null;
    } catch (_) {
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  void _forceLogout() {
    TokenStoreLocal.removeToken();
    Get.offAllNamed(Routes.LOGIN);
  }
}