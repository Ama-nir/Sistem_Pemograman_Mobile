import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/pelanggan_model.dart';
import '../utils/format.dart';

/// Notifikasi lokal untuk pengingat jatuh tempo (fitur perangkat).
class NotifikasiService extends GetxService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _modeTes = false; 

  static const _detail = NotificationDetails(
    android: AndroidNotificationDetails(
      'jatuh_tempo',
      'Pengingat jatuh tempo',
      channelDescription: 'Pengingat saat hutang pelanggan jatuh tempo',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<NotifikasiService> init() async {
    // Zona waktu untuk menjadwalkan notifikasi
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);

    // Android 13+ wajib minta izin notifikasi ke pengguna
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return this;
  }

  /// ID notifikasi (angka) dibuat dari ID pelanggan (teks).
  int _idNotif(String pelangganId) => pelangganId.hashCode & 0x7fffffff;

  /// Jadwalkan pengingat pukul 08.00 di tanggal tenggat.
  /// [id] diisi saat pelanggan baru (ID-nya baru dibuat di service).
  Future<void> jadwalkan(Pelanggan p, {String? id}) async {
    final kunci = id ?? p.id;
    await batalkan(kunci); // hapus jadwal lama dulu
    if (p.lunas) return;

    final sekarang = tz.TZDateTime.now(tz.local);
    final waktu = _modeTes
        ? sekarang.add(const Duration(seconds: 10)) // tes: 10 detik lagi
        : tz.TZDateTime(
            tz.local,
            p.tanggalTenggat.year,
            p.tanggalTenggat.month,
            p.tanggalTenggat.day,
            8, // jam 08.00
          );

    final judul = 'Hutang jatuh tempo hari ini';
    final isi = '${p.nama} - sisa ${Formatter.rupiah(p.jumlahHutang)}';

    if (waktu.isAfter(sekarang)) {
      await _plugin.zonedSchedule(
        id: _idNotif(kunci),
        title: judul,
        body: isi,
        scheduledDate: waktu,
        notificationDetails: _detail,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return;
    }

    // Tenggat hari ini tapi sudah lewat jam 8: tampilkan sekarang
    final hariIni = sekarang.year == waktu.year &&
        sekarang.month == waktu.month &&
        sekarang.day == waktu.day;
    if (hariIni) {
      await _plugin.show(
        id: _idNotif(kunci),
        title: judul,
        body: isi,
        notificationDetails: _detail,
      );
    }
    // Tenggat sudah lewat beberapa hari: tidak dijadwalkan
  }

  Future<void> batalkan(String pelangganId) =>
      _plugin.cancel(id: _idNotif(pelangganId));
}