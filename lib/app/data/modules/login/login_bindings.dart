import 'package:get/get.dart';

import '../login/login_controllers.dart';

/// Membuat LoginController saat halaman login dibuka.
class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}