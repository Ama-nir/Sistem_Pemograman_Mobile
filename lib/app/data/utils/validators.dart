/// Kumpulan fungsi validasi form.
/// Mengembalikan null kalau valid, atau pesan error kalau tidak.
class Validators {
  static final _emailRegex = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    if (!_emailRegex.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != password) return 'Password tidak sama';
    return null;
  }

  static String? wajib(String? value, String namaField) {
    if (value == null || value.trim().isEmpty) return '$namaField wajib diisi';
    return null;
  }

  static String? noHp(String? value) {
    final v = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    if (v.isEmpty) return 'Nomor telepon wajib diisi';
    if (v.length < 9 || v.length > 14) return 'Nomor telepon 9-14 digit';
    if (!v.startsWith('08') && !v.startsWith('628') && !v.startsWith('8')) {
      return 'Nomor harus diawali 08, 628, atau 8';
    }
    return null;
  }

  static String? jumlah(String? value, {bool bolehNol = false}) {
    final v = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    if (v.isEmpty) return 'Jumlah hutang wajib diisi';
    if (!bolehNol && int.parse(v) <= 0) {
      return 'Jumlah hutang harus lebih dari 0';
    }
    return null;
  }
}