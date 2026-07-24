import '../../constants/constant_uri.dart';
import '../../models/login/LoginRequest.dart';
import '../../models/login/LoginResponse.dart';
import '../network/dio_client.dart';   // <-- NEW import
import 'api_service.dart';

class ApiServiceImpl extends ApiService {
  // OLD: final Dio dio = Dio(BaseOptions(baseUrl: ..., headers: ...));
  final _dio = DioClient().dio;   // <-- NEW: shared Dio instance with interceptor, not a fresh one per instance

  @override
  Future<LoginResponse> login({LoginRequest? body}) async {
    final response = await _dio.post(
      ConstantUri.loginPath,   // <-- NEW: uses relative path constant instead of "/api/oauth/token" hardcoded
      data: body?.toJson(),
    );
    if (response.statusCode == 200) {
      return LoginResponse.fromJson(response.data);
    }
    return LoginResponse();
  }

  // OLD: refreshToken() method — REMOVED entirely, moved into DioClient

  @override
  Future<dynamic> getApi(String url, {Map<String, dynamic>? params}) async {
    // OLD: manually built Options(headers: {"Authorization": "Bearer ${TokenStoreLocal.getAccessToken()}"})
    // OLD: manual "if (response.statusCode == 401) { refreshToken(...); getApiRetry(...) }" block
    // NEW: none of that is here anymore — the interceptor in DioClient attaches
    // the token and handles 401 + retry automatically, so this is just a plain GET.
    final response = await _dio.get(url, queryParameters: params);
    return response.data;
  }

  @override
  Future<dynamic> postApi(String url, {dynamic body}) async {
    final response = await _dio.post(url, data: body); // <-- NEW method (wasn't in original)
  }

// OLD: getApiRetry() method — REMOVED, no longer needed since interceptor retries internally
}