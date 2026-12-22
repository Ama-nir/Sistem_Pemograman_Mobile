import 'package:get/get.dart';

import 'app_routes.dart';
import '../modules/detail_pelanggan/detail_pelanggan_binding.dart';
import '../modules/detail_pelanggan/detail_pelanggan_view.dart';
import '../modules/form_pelanggan/form_pelanggan_binding.dart';
import '../modules/form_pelanggan/form_pelanggan_view.dart';
import '../modules/login/login_bindings.dart';
import '../modules/login/login_view.dart';
import '../modules/list_pelanggan/list_pelanggan_bindings.dart';
import '../modules/list_pelanggan/list_pelanggan_view.dart';

/// Menghubungkan setiap route dengan halaman (view) dan binding-nya.
class AppPages {
  static final pages = [
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.pelangganList,
      page: () => const ListPelangganView(),
      binding: ListPelangganBinding(),
    ),
    GetPage(
      name: Routes.formPelanggan,
      page: () => const FormPelangganView(),
      binding: FormPelangganBinding(),
    ),
    GetPage(
      name: Routes.detailPelanggan,
      page: () => const DetailPelangganView(),
      binding: DetailPelangganBinding(),
    ),
  ];
}