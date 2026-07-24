import 'package:demo_access_refresh_token_app/data/local/token_store_local.dart';
import 'package:demo_access_refresh_token_app/modules/home/home_controller.dart';
import 'package:demo_access_refresh_token_app/modules/login/login_view.dart';
import 'package:demo_access_refresh_token_app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    //var controller = Get.put(HomeController());
    return Obx((){
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.cyan,
          title: Text("Home"),
          actions: [
            IconButton(onPressed: (){
              TokenStoreLocal.removeToken();
              //Get.offAll(LoginView());
              Get.offAllNamed(Routes.LOGIN);
            }, icon: Icon(Icons.logout))
          ],
        ),
        // body: controller.loading.value ? CircularProgressIndicator(
        //   color: Colors.cyan,
        // ) : Container(),
        body: controller.loading.value
          ? const Center(
          child: CircularProgressIndicator(color: Colors.cyan),
        ) : ListView.builder(
          itemCount: controller.posts.length,
          itemBuilder: (context, index){
            final post = controller.posts[index];
            return ListTile(
              title: Text(post['title']?.toString() ?? ''),
              subtitle: Text(post['description']?.toString() ?? ''),
            );
          },
        )
      );
    });
  }
}
