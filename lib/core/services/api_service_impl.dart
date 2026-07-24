import '../../constants/constant_uri.dart';
import '../../models/login/LoginRequest.dart';
import '../../models/login/LoginResponse.dart';
import '../network/dio_client.dart';
import 'api_service.dart';

class ApiServiceImpl extends ApiService {
  final _dio = DioClient().dio;

  @override
  Future<LoginResponse> login({LoginRequest? body}) async {
    final response = await _dio.post(
      ConstantUri.loginPath,
      data: body?.toJson(),
    );
    if (response.statusCode == 200) {
      return LoginResponse.fromJson(response.data);
    }
    return LoginResponse();
  }

  @override
  Future<dynamic> getApi(String url, {Map<String, dynamic>? params}) async {
    final response = await _dio.get(url, queryParameters: params);
    return response.data;
  }

  @override
  Future<dynamic> postApi(String url, {dynamic body}) async {
    final response = await _dio.post(url, data: body);
    return response.data;
  }
}