import 'package:get_storage/get_storage.dart';

class TokenStoreLocal {
  static final storage = GetStorage();
  static const String _accessToken = "ACCESS_TOKEN";
  static const String _refreshToken = "REFRESH_TOKEN";
  static void setAccessToken(String token) {
    storage.write(_accessToken, token);
  }

  static void setRefreshToken(String token) {
    storage.write(_refreshToken, token);
  }

  static String getAccessToken() {
    return storage.read(_accessToken) ?? "";
  }

  static String getRefreshToken() {
    return storage.read(_refreshToken) ?? "";
  }
  static removeToken(){
    storage.remove(_accessToken);
    storage.remove(_refreshToken);
  }
}
