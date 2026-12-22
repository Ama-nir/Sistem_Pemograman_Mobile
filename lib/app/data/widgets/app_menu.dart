import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_theme.dart';
import '../controllers/menu_controller.dart';

/// Tombol logo di kiri bawah yang membuka menu Home, Logout, dan Tambah.
/// Pasang sebagai anak terakhir di dalam Stack halaman.
class AppMenu extends StatefulWidget {
  const AppMenu({super.key, this.onAdd, this.addTooltip = 'Tambah'});

  /// Aksi tombol +. Kalau null, tombol + tidak ditampilkan.
  final VoidCallback? onAdd;
  final String addTooltip;

  @override
  State<AppMenu> createState() => _AppMenuState();
}

class _AppMenuState extends State<AppMenu> {
  bool _open = false;

  static const double _margin = 14; // jarak logo dari tepi
  static const double _logoSize = 64; // ukuran tombol logo
  static const double _btnSize = 50; // ukuran tombol menu
  static const double _bgSize = 185; // ukuran latar seperempat lingkaran
  static const double _dist = 82; // jarak tombol menu dari pusat logo

  void _toggle() => setState(() => _open = !_open);
  void _close() => setState(() => _open = false);

  /// Tutup menu dulu, baru jalankan aksinya.
  void _run(VoidCallback action) {
    _close();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final menu = Get.find<AppMenuController>();

    const center = _margin + _logoSize / 2;
    const diag = _dist * 0.7071;
    const half = _btnSize / 2;

    return Stack(
      children: [
        // Ketuk di luar menu untuk menutup
        if (_open)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
            ),
          ),
        Positioned(
          left: 0,
          bottom: 0,
          child: SizedBox(
            width: _bgSize,
            height: _bgSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Latar putih transparan seperempat lingkaran
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    ignoring: !_open,
                    child: AnimatedScale(
                      scale: _open ? 1 : 0,
                      alignment: Alignment.bottomLeft,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        width: _bgSize,
                        height: _bgSize,
                        decoration: const BoxDecoration(
                          color: Color(0xAAFFFFFF),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(_bgSize),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_open) ...[
                  // Atas: Home
                  Positioned(
                    left: center - half,
                    bottom: center + _dist - half,
                    child: _MenuButton(
                      icon: Icons.home_rounded,
                      tooltip: 'Home',
                      size: _btnSize,
                      onTap: () => _run(menu.goHome),
                    ),
                  ),
                  // Miring: Logout
                  Positioned(
                    left: center + diag - half,
                    bottom: center + diag - half,
                    child: _MenuButton(
                      icon: Icons.logout_rounded,
                      tooltip: 'Logout',
                      size: _btnSize,
                      onTap: () => _run(menu.confirmLogout),
                    ),
                  ),
                  // Kanan: Tambah (hanya kalau halaman memberi aksinya)
                  if (widget.onAdd != null)
                    Positioned(
                      left: center + _dist - half,
                      bottom: center - half,
                      child: _MenuButton(
                        icon: Icons.add_rounded,
                        tooltip: widget.addTooltip,
                        size: _btnSize,
                        onTap: () => _run(widget.onAdd!),
                      ),
                    ),
                ],
                // Tombol logo
                Positioned(
                  left: _margin,
                  bottom: _margin,
                  child: _LogoButton(size: _logoSize, onTap: _toggle),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Logo dengan bingkai putih. Ganti Icon dengan Image.asset
/// kalau file logo sudah ada.
class _LogoButton extends StatelessWidget {
  const _LogoButton({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.logoTop, AppColors.logoBottom],
            ),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 34,
          ),
        ),
      ),
    );
  }
}

/// Tombol bulat navy di dalam menu.
class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.navy,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}