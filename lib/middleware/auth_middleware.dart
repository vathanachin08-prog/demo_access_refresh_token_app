import 'package:demo_access_refresh_token_app/data/local/token_store_local.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware{
  int? get priority => 1;

  RouteSettings? redirect(String? route){
    final isLoggedIn = TokenStoreLocal.getAccessToken().isNotEmpty;
    return isLoggedIn ? null : const RouteSettings(name: Routes.LOGIN);
  }
}