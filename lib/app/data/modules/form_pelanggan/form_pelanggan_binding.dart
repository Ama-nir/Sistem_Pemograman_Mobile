import 'package:get/get.dart';

import 'form_pelanggan_controller.dart';

class FormPelangganBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormPelangganController>(() => FormPelangganController());
  }
}