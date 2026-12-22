import 'package:get/get.dart';

import 'app_routes.dart';
import '../modules/login/login_bindings.dart';
import '../modules/login/login_view.dart';
import '../modules/list_pelanggan/list_pelanggan_bindings.dart';
import '../modules/list_pelanggan/list_pelanggan_view.dart';

/// Menghubungkan setiap route dengan halaman (view) dan binding-nya.
/// Binding bertugas membuat controller saat halaman dibuka.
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
  ];
}