import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/auth_controller.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Drawer(
      child: Column(
        children: [
          // Header with Logo
          Container(
            padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
            child: Column(
              children: [
                Image.asset(
                  'assets/image/logoApp.png',
                  height: 100, // Enlarged from 60
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.school, size: 80),
                ),
                const SizedBox(height: 10),
                const Divider(),
              ],
            ),
          ),

          // User Profile Info in Drawer (Optional, usually common in Admin UI)
          Obx(() {
            final profile = authController.userProfile;
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: profile['foto_url'] != null && profile['foto_url'] != ''
                    ? NetworkImage(profile['foto_url'])
                    : null,
                backgroundColor: MainColor.thirdColor,
                child: profile['foto_url'] == null || profile['foto_url'] == ''
                    ? const Icon(Icons.person, color: Colors.white)
                    : null,
              ),
              title: Text(
                profile['nama_lengkap'] ?? 'User Admin',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(profile['role']?.toString().toUpperCase() ?? 'ADMINISTRATOR'),
              onTap: () => Get.toNamed('/user_profile'),
            );
          }),
          const Divider(),

          // Main Menu
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  onTap: () => Get.offNamed('/dashboard_admin'),
                  isSelected: Get.currentRoute == '/dashboard_admin',
                ),
                _buildMenuItem(
                  icon: Icons.check_circle,
                  title: 'Jurnal Mengajar',
                  onTap: () => Get.toNamed('/jurnal_admin'),
                ),
                _buildMenuItem(
                  icon: Icons.calendar_today,
                  title: 'Jadwal Mengajar',
                  onTap: () => Get.toNamed('/jadwal_admin'),
                ),
                _buildMenuItem(
                  icon: Icons.notifications,
                  title: 'Kotak Notifikasi',
                  onTap: () => Get.toNamed('/notifikasi_guru'),
                ),
                _buildMenuItem(
                  icon: Icons.settings,
                  title: 'Pengaturan',
                  onTap: () => Get.toNamed('/pengaturan'),
                ),
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: 'Tentang Aplikasi',
                  onTap: () => Get.toNamed('/tentang_aplikasi'),
                ),

                const Padding(
                  padding: EdgeInsets.only(left: 16.0, top: 20.0, bottom: 10.0),
                  child: Text(
                    "Master Data",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),

                _buildMenuItem(
                  icon: Icons.label,
                  title: 'Periode',
                  onTap: () => Get.toNamed('/master_periode'),
                ),
                _buildMenuItem(
                  icon: Icons.book,
                  title: 'Pelajaran',
                  onTap: () => Get.toNamed('/master_pelajaran'),
                ),
                _buildMenuItem(
                  icon: Icons.access_time,
                  title: 'Jam Pelajaran',
                  onTap: () => Get.toNamed('/master_jam'),
                ),
                _buildMenuItem(
                  icon: Icons.room,
                  title: 'Kelas',
                  onTap: () => Get.toNamed('/master_kelas'),
                ),
                _buildMenuItem(
                  icon: Icons.people,
                  title: 'Guru',
                  onTap: () => Get.toNamed('/master_guru'),
                ),
                _buildMenuItem(
                  icon: Icons.person_add_alt_1,
                  title: 'Siswa',
                  onTap: () => Get.toNamed('/master_siswa'),
                ),
              ],
            ),
          ),

          // Logout
          const Divider(),
          _buildMenuItem(
            icon: Icons.logout,
            title: 'Keluar',
            onTap: () async {
              await authController.supabase.auth.signOut();
              Get.offAllNamed('/login');
            },
            iconColor: Colors.red,
            textColor: Colors.red,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? iconColor,
    Color? textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          mouseCursor: SystemMouseCursors.click,
          hoverColor: MainColor.thirdColor.withValues(alpha: 0.1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? MainColor.thirdColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: MainColor.thirdColor.withValues(alpha: 0.5), width: 1.5)
                  : Border.all(color: Colors.transparent, width: 1.5),
              boxShadow: isSelected ? [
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
                  scale: isSelected ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    icon,
                    color: iconColor ?? (isSelected ? MainColor.thirdColor : Colors.grey[600]),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor ?? (isSelected ? Colors.black87 : Colors.grey[700]),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                      letterSpacing: isSelected ? 0.2 : 0,
                    ),
                  ),
                ),
                if (isSelected)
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
