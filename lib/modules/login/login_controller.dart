import 'package:demo_access_refresh_token_app/core/services/api_service.dart';
import 'package:demo_access_refresh_token_app/core/services/api_service_impl.dart';
import 'package:demo_access_refresh_token_app/data/local/token_store_local.dart';
import 'package:demo_access_refresh_token_app/models/login/LoginRequest.dart';
import 'package:demo_access_refresh_token_app/modules/home/home_view.dart';
import 'package:demo_access_refresh_token_app/modules/splash/splash_view.dart';
import 'package:demo_access_refresh_token_app/routes/app_routes.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  //var apiService = ApiServiceImpl();
  final ApiService _apiService = Get.find<ApiService>();
  var usernameController = TextEditingController().obs;
  var passwordController = TextEditingController().obs;
  var isLoading = false.obs;


  void onLogin() async {
    String username = usernameController.value.text;
    String password = passwordController.value.text;
    if (username.isEmpty) {
      Get.snackbar("Error", "Username is required");
      return;
    }
    if (password.isEmpty) {
      Get.snackbar("Error", "Password is required");
      return;
    }
    isLoading.value = true;
    var loginResponse = await _apiService.login(
      body: LoginRequest(phoneNumber: username, password: password),
    );
    if (loginResponse.accessToken != null) {
      Get.snackbar("Success", "Login Successfully");
      TokenStoreLocal.setAccessToken(loginResponse.accessToken ?? "");
      TokenStoreLocal.setRefreshToken(loginResponse.refreshToken ?? "");
      //Get.offAll(HomeView());
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.snackbar("Error", "Login Fail");
    }
    isLoading.value = false;
  }
  @override
  void onClose() {
    usernameController.value.dispose();
    passwordController.value.dispose();
    super.onClose();
  }
}
