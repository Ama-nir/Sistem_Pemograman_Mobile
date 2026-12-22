import 'package:get/get.dart';

import 'app_routes.dart';
import '../bindings/detail_pelanggan_binding.dart';
import '../views/detail_pelanggan_view.dart';
import '../bindings/form_pelanggan_binding.dart';
import '../views/form_pelanggan_view.dart';
import '../bindings/login_binding.dart';
import '../views/login_view.dart';
import '../bindings/list_pelanggan_binding.dart';
import '../views/list_pelanggan_view.dart';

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