import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jurnal_admin_controller.dart';

class JurnalDetailScreen extends StatelessWidget {
  final Map<String, dynamic> journal;
  const JurnalDetailScreen({super.key, required this.journal});

  @override
  Widget build(BuildContext context) {
    // Use Get.put to ensure the controller exists even if navigated from other screens
    final JurnalAdminController controller = Get.put(JurnalAdminController());
    final status = journal['status'];
    final jadwal = journal['jadwal_mengajar'];
    final teacher = jadwal != null ? jadwal['profiles'] : null;
    final kelas = jadwal != null ? jadwal['master_kelas'] : null;
    final mapel = jadwal != null ? jadwal['master_mata_pelajaran'] : null;
    final stats = journal['stats'];

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        title: const Text('Jurnal Mengajar', style: TextStyle(color: Colors.white)),
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          Obx(() {
            // Reordered to ensure observable is ALWAYS read, preventing GetX "improper use" error when status is approved
            final isJournalValidated = controller.showSuccessCheck.value || journal['status'] == 'approved';
            if (isJournalValidated) {
              return const Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: Icon(Icons.check, color: Colors.white, size: 28),
              );
            }
            return const SizedBox.shrink();
          })
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Classroom Photo Gallery
            Builder(
              builder: (context) {
                if (journal['foto_lampiran_url'] == null || journal['foto_lampiran_url'].isEmpty) {
                  return Container(
                    height: 250,
                    width: double.infinity,
                    color: Colors.grey[900],
                    child: const Center(child: Icon(Icons.image, size: 80, color: Colors.white24)),
                  );
                }
                
                List<String> imageUrls = journal['foto_lampiran_url'].split(',');
                int currentIndex = 0;
                return StatefulBuilder(
                  builder: (context, setState) {
                    return SizedBox(
                      height: 250,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          PageView.builder(
                            itemCount: imageUrls.length,
                            onPageChanged: (index) => setState(() => currentIndex = index),
                            itemBuilder: (context, index) {
                              return Image.network(
                                imageUrls[index].trim(),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(color: Colors.grey[900], child: const Icon(Icons.image_not_supported, size: 80, color: Colors.white24)),
                              );
                            },
                          ),
                          if (imageUrls.length > 1)
                            Positioned(
                              bottom: 12,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${currentIndex + 1}/${imageUrls.length}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                );
              }
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    teacher != null ? teacher['nama_lengkap'] : 'Nama Guru',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kelas != null ? kelas['nama_kelas'] : '-',
                    style: TextStyle(
                      color: MainColor.thirdColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    mapel != null ? mapel['nama_mata_pelajaran'] : '-',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 24),

                  // Date and Time
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MainColor.thirdColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.calendar_month_rounded, color: MainColor.thirdColor, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        journal['tanggal'] != null 
                          ? DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(journal['tanggal']))
                          : '-',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 30),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.access_time_filled_rounded, color: Colors.blueAccent, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _getTimeRange(jadwal), // Helper for time range
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Materi:', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    journal['materi'] ?? '-',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Catatan (Materi content)
                  const Text('Catatan Guru:', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    journal['catatan'] ?? '-',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                  ),

                  const SizedBox(height: 32),

                  // Attendance Stats
                  Row(
                    children: [
                      _buildStatBox('Hadir', stats?['hadir']?.toString() ?? '0', Colors.green),
                      const SizedBox(width: 8),
                      _buildStatBox('Sakit', stats?['sakit']?.toString() ?? '0', Colors.blue),
                      const SizedBox(width: 8),
                      _buildStatBox('Izin', stats?['izin']?.toString() ?? '0', Colors.amber),
                      const SizedBox(width: 8),
                      _buildStatBox('Alpha', stats?['alpha']?.toString() ?? '0', Colors.red),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Student Absence Details
                  FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
                    future: controller.getPresensiDetail(journal['id']),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }
                      if (!snapshot.hasData) return const SizedBox.shrink();

                      final grouped = snapshot.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (grouped['S']!.isNotEmpty) _buildStudentListSection('Sakit', grouped['S']!, Colors.blue),
                          if (grouped['I']!.isNotEmpty) _buildStudentListSection('Izin', grouped['I']!, Colors.amber),
                          if (grouped['A']!.isNotEmpty) _buildStudentListSection('Alpha', grouped['A']!, Colors.red),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  const SizedBox(height: 40),

                  // Action Details
                  Obx(() {
                    // Success (Approved)
                    if (controller.showSuccessCheck.value || status == 'approved') {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                        ),
                        child: const Text(
                          "Jurnal telah divalidasi. Tidak perlu perbaikan oleh guru.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      );
                    }

                    // Rejected (Returned to Guru)
                    if (controller.showRejectedCheck.value || status == 'rejected') {
                      final catatan = journal['catatan_admin'] ?? controller.catatanAdminController.text;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Jurnal telah dikembalikan ke guru untuk direvisi. Menunggu revisi guru.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            if (catatan != null && catatan.toString().isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                "Alasan: $catatan",
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ]
                          ],
                        ),
                      );
                    }
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Catatan Admin (Opsional):', style: TextStyle(color: Colors.white54, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controller.catatanAdminController,
                          style: const TextStyle(color: Colors.white),
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Alasan penolakan...',
                            hintStyle: const TextStyle(color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        AnimatedOpacity(
                          opacity: controller.showSuccessCheck.value ? 0.0 : 1.0,
                          duration: const Duration(seconds: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: 60,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: controller.isValidating.value 
                                          ? Colors.red.withValues(alpha: 0.35)
                                          : Colors.redAccent,
                                      foregroundColor: controller.isValidating.value
                                          ? Colors.white.withValues(alpha: 0.35)
                                          : Colors.white,
                                      elevation: controller.isValidating.value ? 0 : 4,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    onPressed: (controller.isValidating.value || controller.showSuccessCheck.value)
                                        ? null
                                        : () => controller.rejectJournal(journal['id'], teacher?['id']),
                                    child: const Text('Tolak', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: 60,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: controller.isValidating.value 
                                          ? Colors.green.withValues(alpha: 0.35)
                                          : Colors.green,
                                      foregroundColor: controller.isValidating.value
                                          ? Colors.white.withValues(alpha: 0.35)
                                          : Colors.white,
                                      elevation: controller.isValidating.value ? 0 : 4,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    onPressed: (controller.isValidating.value || controller.showSuccessCheck.value)
                                        ? null
                                        : () => controller.validateJournal(journal['id']),
                                    child: controller.isValidating.value
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : const Text('Validasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTimeRange(dynamic jadwal) {
    if (jadwal == null || jadwal['master_jam'] == null) return '07.40 - 08.20';
    final jam = jadwal['master_jam'];
    return jam['waktu_reguler'] ?? jam['waktu_puasa'] ?? '-';
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1), 
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                color: color, 
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentListSection(String title, List<Map<String, dynamic>> students, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Siswa $title:',
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...students.map((s) {
          final ket = s['keterangan'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.circle, size: 8, color: Colors.white38),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: s['nama_siswa'] ?? 'Unknown',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      children: [
                        if (ket != null && ket.toString().isNotEmpty)
                          TextSpan(
                            text: ' ($ket)',
                            style: TextStyle(color: MainColor.thirdColor, fontSize: 12, fontStyle: FontStyle.italic),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }
}
