import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/guru_controller.dart';
import 'guru_detail_screen.dart';

class TeacherListScreen extends StatelessWidget {
  const TeacherListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GuruController controller = Get.put(GuruController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Guru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.filterTeachers,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Pencarian',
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
          
          // List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.filteredTeachers.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.filteredTeachers.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada data guru untuk periode ini',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchTeachers,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredTeachers.length,
                  itemBuilder: (context, index) {
                    final t = controller.filteredTeachers[index];
                    final fotoUrl = t['foto_url'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: MainColor.thirdColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white24,
                          backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl) : null,
                          child: fotoUrl == null 
                              ? const Icon(Icons.person, color: Colors.white, size: 30) 
                              : null,
                        ),
                        title: Text(
                          t['nama_lengkap'] ?? '-',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          t['taught_subjects'] ?? '-',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Colors.white),
                        onTap: () => Get.to(() => TeacherDetailScreen(guruId: t['id'])),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
