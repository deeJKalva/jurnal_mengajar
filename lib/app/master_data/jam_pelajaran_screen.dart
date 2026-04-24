import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/jam_pelajaran_controller.dart';
import '../controllers/pengaturan_controller.dart';
import 'jam_pelajaran_form_screen.dart';

class JamPelajaranScreen extends StatelessWidget {
  const JamPelajaranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final JamPelajaranController controller = Get.put(JamPelajaranController());
    final PengaturanController settingsController = Get.find<PengaturanController>();

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Jam Pelajaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
            onPressed: () => Get.to(() => const JamPelajaranFormScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.filterJam,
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
              if (controller.isLoading.value && controller.filteredJam.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.filteredJam.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada data jam pelajaran',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchJam,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredJam.length,
                  itemBuilder: (context, index) {
                    final jam = controller.filteredJam[index];
                    final String globalTipe = settingsController.selectedTipeWaktu.value;
                    
                    final bool isPuasaMode = globalTipe == 'puasa';
                    final String waktu = (jam[isPuasaMode ? 'waktu_puasa' : 'waktu_reguler'] ?? '-').toString();
                    
                    // We can still show which record it is
                    final bool hasDataForThisMode = waktu != '-';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: hasDataForThisMode 
                            ? MainColor.thirdColor 
                            : MainColor.thirdColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(15),
                        border: hasDataForThisMode ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1) : null,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: hasDataForThisMode ? Colors.white24 : Colors.white10,
                          child: Text(
                            jam['jam_ke'].toString(),
                            style: TextStyle(
                              color: hasDataForThisMode ? Colors.white : Colors.white24, 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              waktu,
                              style: TextStyle(
                                color: hasDataForThisMode ? Colors.white : Colors.white24,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isPuasaMode ? Colors.orange : Colors.blue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isPuasaMode ? 'PUASA' : 'REGULER',
                                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          isPuasaMode ? 'Waktu Sedang Mode Puasa' : 'Waktu Sedang Mode Reguler',
                          style: TextStyle(
                            color: hasDataForThisMode ? Colors.white54 : Colors.white10, 
                            fontSize: 12
                          ),
                        ),
                        trailing: Icon(Icons.chevron_right, color: hasDataForThisMode ? Colors.white : Colors.white12),
                        onTap: () => Get.to(() => JamPelajaranFormScreen(jam: jam)),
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
