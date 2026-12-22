import 'package:get/get.dart';

import '../services/pelanggan_services.dart';
import '../controllers/list_pelanggan_controller.dart';

/// Membuat ListPelangganController saat halaman daftar pelanggan dibuka.
class ListPelangganBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PelangganService>()) {
      Get.put(PelangganService(), permanent: true);
    }
    Get.lazyPut<ListPelangganController>(() => ListPelangganController());
  }
}