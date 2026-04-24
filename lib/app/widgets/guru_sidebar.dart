import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/guru_dashboard_controller.dart';

class GuruSidebar extends StatelessWidget {
  final VoidCallback? onClose;
  const GuruSidebar({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GuruDashboardController>();
    return Container(
      width: 260,
      color: MainColor.primaryColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MainColor.thirdColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.menu_book_rounded,
                            color: MainColor.thirdColor, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jurnal',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            'Mengajar',
                            style: TextStyle(
                              color: MainColor.thirdColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            const SizedBox(height: 16),

            // Navigation Items
            _buildNavItem(
              icon: Icons.dashboard_rounded,
              label: 'Dashboard',
              routeName: '/dashboard_guru',
            ),
            _buildNavItem(
              icon: Icons.calendar_month_rounded,
              label: 'Jadwal Mengajar',
              routeName: '/jadwal_guru',
              useToNamed: true,
            ),
            _buildNavItem(
              icon: Icons.book_rounded,
              label: 'Jurnal Mengajar',
              routeName: '/jurnal_guru',
              useToNamed: true,
            ),
            _buildNavItem(
              icon: Icons.notifications_active_rounded,
              label: 'Kotak Notifikasi',
              routeName: '/notifikasi_guru',
              useToNamed: true,
            ),
            _buildNavItem(
              icon: Icons.info_outline_rounded,
              label: 'Tentang Aplikasi',
              routeName: '/tentang_aplikasi',
              useToNamed: true,
            ),

            const Spacer(),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),

            // Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: const Icon(
                  Icons.logout_rounded,
                  color: Colors.redAccent,
                ),
                title: const Text('Keluar',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                onTap: controller.logout,
                hoverColor: Colors.red.withValues(alpha: 0.1),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required String routeName,
    bool useToNamed = false,
  }) {
    final bool isActive = Get.currentRoute == routeName;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            if (!isActive) {
              if (useToNamed) {
                Get.toNamed(routeName);
              } else {
                Get.offAllNamed(routeName);
              }
            }
          },
          borderRadius: BorderRadius.circular(12),
          mouseCursor: SystemMouseCursors.click,
          hoverColor: MainColor.thirdColor.withValues(alpha: 0.1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isActive
                  ? MainColor.thirdColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(color: MainColor.thirdColor.withValues(alpha: 0.5), width: 1.5)
                  : Border.all(color: Colors.transparent, width: 1.5),
              boxShadow: isActive ? [
                BoxShadow(
                  color: MainColor.thirdColor.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ] : null,
            ),
            child: Row(
              children: [
                AnimatedScale(
                  scale: isActive ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    icon,
                    color: isActive ? MainColor.thirdColor : Colors.white60,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white60,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                      letterSpacing: isActive ? 0.2 : 0,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: MainColor.thirdColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: MainColor.thirdColor.withValues(alpha: 0.5),
                          blurRadius: 4,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
