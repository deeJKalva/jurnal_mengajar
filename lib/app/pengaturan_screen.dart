import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'color.dart';
import 'controllers/pengaturan_controller.dart';

class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PengaturanController controller = Get.put(PengaturanController());

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        title: const Text(
          'Pengaturan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.periods.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Periode',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _buildDropdownContainer(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<dynamic>(
                    value: controller.selectedPeriodId.value,
                    hint: const Text('Pilih Periode', style: TextStyle(color: Colors.white24)),
                    items: controller.periods.map((p) {
                      return DropdownMenuItem(
                        value: p['id'],
                        child: Text(p['nama_periode']),
                      );
                    }).toList(),
                    onChanged: (val) => controller.selectedPeriodId.value = val,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E1E1E),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              const Text(
                'Batas Input Jurnal',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _buildDropdownContainer(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedBatasInput.value,
                    items: List.generate(7, (i) => i + 1).map((day) {
                      return DropdownMenuItem(
                        value: '$day',
                        child: Text('$day Hari'),
                      );
                    }).toList(),
                    onChanged: (val) => controller.selectedBatasInput.value = val ?? '3',
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E1E1E),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),

              const Text(
                'Tipe Waktu Pelajaran',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              _buildDropdownContainer(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedTipeWaktu.value,
                    items: const [
                      DropdownMenuItem(value: 'reguler', child: Text('Waktu Reguler')),
                      DropdownMenuItem(value: 'puasa', child: Text('Waktu Puasa')),
                    ],
                    onChanged: (val) => controller.selectedTipeWaktu.value = val ?? 'reguler',
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E1E1E),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                  ),
                ),
              ),
              
              const Spacer(),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4DBAD9), // Light blue from mockup
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () => controller.saveSettings(),
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Simpan',
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
    );
  }
}
