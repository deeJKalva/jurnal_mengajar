import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/siswa_controller.dart';
import 'siswa_form_screen.dart';
import 'siswa_detail_screen.dart';

class SiswaScreen extends StatelessWidget {
  const SiswaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SiswaController controller = Get.put(SiswaController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Data Siswa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
            onPressed: () => Get.to(() => const SiswaFormScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics section
          _buildStatsSection(controller),
          
          // Search Bar & Toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.searchController,
                    onChanged: controller.filterSiswa,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau NISN...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search, color: Colors.white54),
                      fillColor: Colors.white.withValues(alpha: 0.1),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() => IconButton(
                  icon: Icon(
                    controller.isAllExpanded.value ? Icons.unfold_less : Icons.unfold_more,
                    color: Colors.white70,
                  ),
                  tooltip: controller.isAllExpanded.value ? 'Collapse All' : 'Expand All',
                  onPressed: controller.toggleAllExpanded,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                  ),
                )),
              ],
            ),
          ),
          
          // List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.groupedSiswa.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.groupedSiswa.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada data siswa',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchSiswa,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: controller.groupedSiswa.entries.map((entry) {
                    return _buildAlphabetGroup(entry.key, entry.value, controller);
                  }).toList(),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(SiswaController controller) {
    return Container(
      height: 120,
      margin: const EdgeInsets.only(top: 8),
      child: Obx(() => ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _buildStatCard('Total Siswa', (controller.totalActive.value + controller.totalTransferredIn.value).toString(), Colors.grey.shade200, Icons.people, textColor: Colors.black87),
          _buildStatCard('Siswa Baru', controller.totalActive.value.toString(), Colors.green.shade800, Icons.person_add),
          _buildStatCard('Siswa Lulus', controller.totalGraduated.value.toString(), MainColor.thirdColor, Icons.school),
          _buildStatCard('Pindah Keluar', controller.totalTransferredOut.value.toString(), Colors.orange.shade800, Icons.exit_to_app),
          _buildStatCard('Pindah Masuk', controller.totalTransferredIn.value.toString(), Colors.purple.shade800, Icons.login),
        ],
      )),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon, {Color? textColor}) {
    final Color fg = textColor ?? Colors.white;
    final Color fgSub = textColor != null ? textColor.withValues(alpha: 0.65) : Colors.white70;
    return Container(
      width: 150,
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: fgSub, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: TextStyle(color: fgSub, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAlphabetGroup(String letter, List<Map<String, dynamic>> students, SiswaController controller) {
    return Obx(() => Theme(
      data: ThemeData().copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: PageStorageKey(letter + controller.isAllExpanded.value.toString()),
        initiallyExpanded: controller.isAllExpanded.value,
        title: Text(
          letter,
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        iconColor: Colors.white70,
        collapsedIconColor: Colors.white70,
        children: students.map((siswa) {
          final kelas = siswa['master_kelas'] != null ? siswa['master_kelas']['nama_kelas'] : 'Tanpa Kelas';
          final String status = siswa['status'] ?? 'Baru';
          
          // Determine colors based on status
          final Color bgColor;
          final Color avatarBg;
          final Color avatarFg;
          
          switch (status) {
            case 'Baru':
              bgColor = Colors.green.shade800.withValues(alpha: 0.25);
              avatarBg = Colors.green.withValues(alpha: 0.15);
              avatarFg = Colors.green;
              break;
            case 'Pindah Masuk':
              bgColor = Colors.purple.shade800.withValues(alpha: 0.25);
              avatarBg = Colors.green.withValues(alpha: 0.15);
              avatarFg = Colors.green;
              break;
            case 'Lulus':
              bgColor = MainColor.thirdColor.withValues(alpha: 0.25);
              avatarBg = Colors.red.withValues(alpha: 0.15);
              avatarFg = Colors.redAccent;
              break;
            case 'Pindah Keluar':
              bgColor = Colors.orange.shade800.withValues(alpha: 0.25);
              avatarBg = Colors.red.withValues(alpha: 0.15);
              avatarFg = Colors.redAccent;
              break;
            default:
              bgColor = MainColor.thirdColor.withValues(alpha: 0.3);
              avatarBg = Colors.green.withValues(alpha: 0.15);
              avatarFg = Colors.green;
          }
          return Container(
            margin: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: avatarBg,
                child: Text(
                  siswa['nama_siswa'].toString().substring(0, 1).toUpperCase(),
                  style: TextStyle(color: avatarFg, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                siswa['nama_siswa'],
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'NISN: ${siswa['nisn'] ?? '-'} • $kelas',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.white38),
              onTap: () => Get.to(() => SiswaDetailScreen(siswa: siswa)),
            ),
          );
        }).toList(),
      ),
    ));
  }
}
