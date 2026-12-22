import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/// Semua urusan Authentication ada di sini.
class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// User yang sedang login (null kalau belum login).
  User? get currentUser => _auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  /// Login dengan email dan password.
  Future<User?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  /// Membuat akun baru. Setelah berhasil, Firebase otomatis
  /// membuat user tersebut langsung dalam keadaan login.
  Future<User?> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesanError(e.code));
    }
  }

  Future<void> logout() => _auth.signOut();

  /// Mengubah kode error Firebase menjadi pesan bahasa Indonesia.
  String _pesanError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Login email/password belum diaktifkan di Firebase Console.';
      default:
        return 'Terjadi kesalahan ($code). Coba lagi.';
    }
  }
}

/// Error khusus autentikasi yang pesannya siap ditampilkan ke pengguna.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}