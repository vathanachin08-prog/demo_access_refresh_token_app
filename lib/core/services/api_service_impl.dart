import 'package:demo_access_refresh_token_app/constants/constant_uri.dart';
import 'package:demo_access_refresh_token_app/core/services/api_service.dart';
import 'package:demo_access_refresh_token_app/data/local/token_store_local.dart';
import 'package:demo_access_refresh_token_app/models/login/LoginRequest.dart';
import 'package:demo_access_refresh_token_app/models/login/LoginResponse.dart';
import 'package:demo_access_refresh_token_app/models/login/RefreshTokenRequest.dart';
import 'package:demo_access_refresh_token_app/modules/login/login_view.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
// import 'package:http/http.dart' as httpClient;
import 'package:dio/dio.dart';

class ApiServiceImpl extends ApiService {
  // var headers = {"Content-Type": "application/json"};
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ConstantUri.baseUri,
      headers: {
        "Content-Type": "application/json",
      },
    ),
  );
  @override
  Future<LoginResponse> login({LoginRequest? body}) async {
    // var url = Uri.parse(ConstantUri.login);
    // var response = await dio.post(
    //   "/api/oauth/token",
    //   data: body?.toJson(),
    // );
    final response = await dio.post(
      "/api/oauth/token",
      data: body?.toJson(),
    );
    if (response.statusCode == 200) {
      // var loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
      // return loginResponse;
      return LoginResponse.fromJson(response.data);
    }
    return LoginResponse();
  }

  @override
  Future<LoginResponse> refreshToken(String token) async {
    // var url = Uri.parse(ConstantUri.refreshToken);
    // var refreshTokenBody = new RefreshTokenRequest(refreshToken: token);
    // var response = await httpClient.post(
    //   url,
    //   body: jsonEncode(refreshTokenBody.toJson()),
    //   headers: headers,
    // );
    final refreshTokenBody = RefreshTokenRequest(
      refreshToken: token,
    );

    final response = await dio.post(
      "/api/oauth/refresh",
      data: refreshTokenBody.toJson(),
    );
    if (response.statusCode == 200) {
      // var loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
      // return loginResponse;
      return LoginResponse.fromJson(response.data);
    }
    return LoginResponse();
  }

  @override
  Future<dynamic> getApi(String url, {String? param}) async {
    // dynamic responseBody;
    // headers["Authorization"] = "Bearer ${TokenStoreLocal.getAccessToken()}";
    // var response = await httpClient.get(Uri.parse(url), headers: headers);
    final response = await dio.get(
      url,
      options: Options(
        headers: {
          "Authorization":
          "Bearer ${TokenStoreLocal.getAccessToken()}",
        },
      ),
    );
    if (response.statusCode == 200) {
      // responseBody = response.body;
      return response.data;
    } else if (response.statusCode == 401) {
      // var refreshResponse = await refreshToken(TokenStoreLocal.getRefreshToken());
      final refreshResponse = await refreshToken(
        TokenStoreLocal.getRefreshToken(),
      );

      if (refreshResponse.accessToken == null) {
        // Get.offAll(LoginView());
        Get.offAll(() => const LoginView());
        return null;
      }
      return await getApiRetry(url, param: param);
      // else {
      //   responseBody = await getApiRetry(url, param: param);
      // }

    }
    return null;
  }

  // dynamic getApiRetry(String url, {String? param}) async {
  //   headers["Authorization"] = "Bearer ${TokenStoreLocal.getAccessToken()}";
  //   var response = await httpClient.get(Uri.parse(url), headers: headers);
  //   return response.body;
  // }
  Future<dynamic> getApiRetry(
      String url, {
        String? param,
      }) async {
    final response = await dio.get(
      url,
      options: Options(
        headers: {
          "Authorization":
          "Bearer ${TokenStoreLocal.getAccessToken()}",
        },
      ),
    );
    return response.data;
  }
}
