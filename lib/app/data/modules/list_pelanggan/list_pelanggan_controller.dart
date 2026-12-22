import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../pelanggan_model.dart';
import '../../services/pelanggan_services.dart';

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

  /// Mendengarkan data pelanggan dari Firestore secara realtime.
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

  void goTambah() {
    // TODO: ganti dengan Get.toNamed(Routes.pelangganForm) setelah halaman form dibuat
    _segera('Halaman tambah pelanggan');
  }

  void openDetail(Pelanggan p) {
    // TODO: ganti dengan Get.toNamed(Routes.pelangganDetail, arguments: p)
    _segera('Detail ${p.nama}');
  }

  void _segera(String nama) {
    Get.snackbar(
      'Segera',
      '$nama dibuat di tahap berikutnya.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}