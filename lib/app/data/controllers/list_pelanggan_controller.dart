import 'dart:async';

import 'package:get/get.dart';

import '../models/pelanggan_model.dart';
import '../routes/app_routes.dart';
import '../services/pelanggan_services.dart';

class ListPelangganController extends GetxController {
  final PelangganService _service = Get.find<PelangganService>();

  final pelanggan = <Pelanggan>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  StreamSubscription<List<Pelanggan>>? _sub;

  @override
  void onInit() {
    super.onInit();
    fetchPelanggan();
  }

  void fetchPelanggan() {
    isLoading.value = true;
    errorMessage.value = null;
    _sub?.cancel();
    _sub = _service.streamPelanggan().listen(
      (data) {
        pelanggan.assignAll(data);
        isLoading.value = false;
      },
      onError: (_) {
        errorMessage.value =
            'Gagal memuat data pelanggan.\nPeriksa koneksi internet.';
        isLoading.value = false;
      },
    );
  }

  void goTambah() => Get.toNamed(Routes.formPelanggan);

  void openDetail(Pelanggan p) =>
      Get.toNamed(Routes.detailPelanggan, arguments: p);

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}