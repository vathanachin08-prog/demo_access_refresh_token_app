import 'package:demo_access_refresh_token_app/constants/constant_uri.dart';
import 'package:demo_access_refresh_token_app/core/services/api_service.dart';
import 'package:demo_access_refresh_token_app/core/services/api_service_impl.dart';
import 'package:get/get.dart';

class HomeController extends GetxController{

  //var apiService = ApiServiceImpl();
  final ApiService _apiService = Get.find<ApiService>();
  var loading = false.obs;
  var posts = [].obs;
  @override
  void onInit() {
    _getAllPost();
    super.onInit();
  }

  Future<void> _getAllPost() async{
    loading.value = true;
    try{
      final response = await _apiService.getApi(
        ConstantUri.postListPath,
        params: {"page": 0, "size": 10, "status":"ACT"},
      );
      posts.value = response?['content'] ?? [];
    }finally{
      loading.value = false;
    }
  }
}
