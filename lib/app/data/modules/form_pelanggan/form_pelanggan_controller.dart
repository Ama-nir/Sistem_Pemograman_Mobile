import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../pelanggan_model.dart';
import '../../services/pelanggan_services.dart';
import '../../utils/format.dart';
import '../../utils/pesan.dart';

/// Mode Tambah: dibuka tanpa arguments.
/// Mode Edit  : dibuka dengan arguments berupa Pelanggan.
class FormPelangganController extends GetxController {
  final PelangganService _service = Get.find<PelangganService>();

  final formKey = GlobalKey<FormState>();
  final namaC = TextEditingController();
  final noHpC = TextEditingController();
  final jumlahC = TextEditingController();
  final catatanC = TextEditingController();

  final tanggalMasuk = DateTime.now().obs;
  final tanggalTenggat = Rxn<DateTime>();
  final tanggalError = RxnString();
  final isSaving = false.obs;

  Pelanggan? _lama;
  bool get isEdit => _lama != null;
  String get namaLama => _lama?.nama ?? '';

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is Pelanggan) {
      _lama = arg;
      namaC.text = arg.nama;
      noHpC.text = arg.noHp;
      jumlahC.text = Formatter.ribuan(arg.jumlahHutang);
      catatanC.text = arg.catatan;
      tanggalMasuk.value = arg.tanggalMasuk;
      tanggalTenggat.value = arg.tanggalTenggat;
    }
  }

  Future<void> pilihTanggalMasuk() async {
    final hasil = await _pilihTanggal(tanggalMasuk.value);
    if (hasil != null) {
      tanggalMasuk.value = hasil;
      tanggalError.value = null;
    }
  }

  Future<void> pilihTanggalTenggat() async {
    final hasil =
        await _pilihTanggal(tanggalTenggat.value ?? tanggalMasuk.value);
    if (hasil != null) {
      tanggalTenggat.value = hasil;
      tanggalError.value = null;
    }
  }

  Future<DateTime?> _pilihTanggal(DateTime awal) {
    return showDatePicker(
      context: Get.context!,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  bool _cekTanggal() {
    final tenggat = tanggalTenggat.value;
    if (tenggat == null) {
      tanggalError.value = 'Tanggal tenggat wajib dipilih';
      return false;
    }
    if (DateUtils.dateOnly(tenggat)
        .isBefore(DateUtils.dateOnly(tanggalMasuk.value))) {
      tanggalError.value = 'Tenggat tidak boleh sebelum tanggal masuk';
      return false;
    }
    tanggalError.value = null;
    return true;
  }

  Future<void> simpan() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final formOk = formKey.currentState?.validate() ?? false;
    final tanggalOk = _cekTanggal();
    if (!formOk || !tanggalOk) return;

    final data = Pelanggan(
      id: _lama?.id ?? '',
      nama: namaC.text.trim(),
      noHp: Formatter.noHp(noHpC.text),
      jumlahHutang: Formatter.angka(jumlahC.text),
      tanggalMasuk: tanggalMasuk.value,
      tanggalTenggat: tanggalTenggat.value!,
      catatan: catatanC.text.trim(),
    );

    isSaving.value = true;
    try {
      final online =
          isEdit ? await _service.update(data) : await _service.tambah(data);
      isSaving.value = false;
      Get.back(result: data);
      if (online) {
        Pesan.sukses(isEdit ? 'Perubahan disimpan.' : 'Pelanggan ditambahkan.');
      } else {
        Pesan.info('Tersimpan di HP, akan dikirim saat online.');
      }
    } catch (_) {
      isSaving.value = false;
      Pesan.gagal('Gagal menyimpan. Coba lagi.');
    }
  }

  @override
  void onClose() {
    namaC.dispose();
    noHpC.dispose();
    jumlahC.dispose();
    catatanC.dispose();
    super.onClose();
  }
}