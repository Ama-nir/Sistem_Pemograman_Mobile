import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'firebase_options.dart';
import 'app/data/controllers/menu_controller.dart';
import 'app/data/routes/app_pages.dart';
import 'app/data/routes/app_routes.dart';
import 'app/data/services/auth.dart';
import 'app/data/services/local_db.dart';
import 'app/data/services/notifikasi.dart';
import 'app/data/services/pelanggan_services.dart';
import 'app/data/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tampilan selalu tegak (portrait)
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 1. Sambungkan aplikasi ke Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Daftarkan service & controller bersama sekali untuk seluruh aplikasi.
  //    Urutan penting: PelangganService butuh Auth, LocalDb, dan Notifikasi.
  Get.put(AuthService(), permanent: true);
  await Get.putAsync(() => LocalDbService().init(), permanent: true);
  await Get.putAsync(() => NotifikasiService().init(), permanent: true);
  Get.put(PelangganService(), permanent: true);
  Get.put(AppMenuController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthService>();

    return GetMaterialApp(
      title: 'Warung Utang',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Halaman utama = daftar pelanggan (kalau sudah login)
      initialRoute: auth.isLoggedIn ? Routes.pelangganList : Routes.login,
      getPages: AppPages.pages,
    );
  }
}
