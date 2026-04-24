import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/periode_controller.dart';
import 'periode_form_screen.dart';

class PeriodeScreen extends StatelessWidget {
  const PeriodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PeriodeController controller = Get.put(PeriodeController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Periode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
            onPressed: () => Get.to(() => const PeriodeFormScreen()),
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
              onChanged: controller.filterPeriode,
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
              if (controller.isLoading.value && controller.filteredPeriode.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (controller.filteredPeriode.isEmpty) {
                return const Center(
                  child: Text(
                    'Tidak ada data periode',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchPeriode,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredPeriode.length,
                  itemBuilder: (context, index) {
                    final periode = controller.filteredPeriode[index];
                    final isActive = periode['is_active'] == true;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isActive ? MainColor.thirdColor : MainColor.secondaryColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        title: Text(
                          periode['nama_periode'] ?? '-',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: Colors.white),
                        onTap: () => Get.to(() => PeriodeFormScreen(periode: periode)),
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
