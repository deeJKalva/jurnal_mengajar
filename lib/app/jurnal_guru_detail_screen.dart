import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'color.dart';
import 'controllers/jurnal_guru_detail_controller.dart';
import 'controllers/auth_controller.dart';

class JurnalGuruDetailScreen extends StatelessWidget {
  final Map<String, dynamic> journal;
  final DateTime selectedDate;
  // Needs the raw schedule for routing to edit
  final Map<String, dynamic> schedule; 

  const JurnalGuruDetailScreen({
    super.key, 
    required this.journal, 
    required this.selectedDate,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    final JurnalGuruDetailController controller = Get.put(JurnalGuruDetailController());
    final AuthController authController = Get.find<AuthController>();
    
    final status = journal['status']; // 'pending', 'approved', 'rejected'
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';
    
    final jadwalData = journal['jadwal'];
    final kelas = jadwalData != null ? jadwalData['master_kelas'] : null;
    final mapel = jadwalData != null ? jadwalData['master_mata_pelajaran'] : null;
    final stats = journal['stats'];

    String statusText = '';
    Color statusColor = Colors.white;
    Color statusBgColor = Colors.transparent;

    if (isApproved) {
      statusText = 'Jurnal mengajar telah divalidasi oleh admin';
      statusColor = Colors.green;
      statusBgColor = Colors.green.withValues(alpha: 0.1);
    } else if (isRejected) {
      statusText = 'Jurnal mengajar ditolak oleh admin, harap melakukan revisi\n\nCatatan Admin: ${journal['catatan_admin'] ?? '-'}';
      statusColor = Colors.redAccent;
      statusBgColor = Colors.redAccent.withValues(alpha: 0.1);
    } else {
      statusText = 'Jurnal mengajar belum divalidasi/ditolak oleh admin';
      statusColor = Colors.black87;
      statusBgColor = Colors.white;
    }

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        title: const Text('Detail Jurnal', style: TextStyle(color: Colors.white)),
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gallery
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
                    authController.userProfile['nama_lengkap'] ?? 'Nama Guru',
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
                        DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(journal['tanggal'])),
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  const Text('Materi:', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      journal['materi'] ?? '-',
                      style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Catatan Guru:', style: TextStyle(color: Colors.white54, fontSize: 14)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      (journal['catatan'] != null && journal['catatan'].toString().isNotEmpty) 
                          ? journal['catatan'] 
                          : 'Tidak ada catatan',
                      style: const TextStyle(color: Colors.white70, fontSize: 15, fontStyle: FontStyle.italic),
                    ),
                  ),

                  const SizedBox(height: 30),
                  
                  // Stats Section
                  Row(
                    children: [
                      Icon(Icons.people_alt_outlined, color: MainColor.thirdColor, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Ringkasan Kehadiran',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatBox('Hadir', stats != null ? stats['hadir']?.toString() : '0', Colors.green),
                      const SizedBox(width: 8),
                      _buildStatBox('Sakit', stats != null ? stats['sakit']?.toString() : '0', Colors.blue),
                      const SizedBox(width: 8),
                      _buildStatBox('Izin', stats != null ? stats['izin']?.toString() : '0', Colors.amber),
                      const SizedBox(width: 8),
                      _buildStatBox('Alpha', stats != null ? stats['alpha']?.toString() : '0', Colors.red),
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

                  const SizedBox(height: 40),

                  // Status Panel Replacement
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Center(
                      child: Text(
                        statusText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),

                  if (!isApproved) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MainColor.thirdColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                        ),
                        onPressed: () {
                          // Note: Use off so it overrides current detail, or simply go over
                          Get.toNamed('/jurnal_form', arguments: {
                            'schedule': schedule,
                            'date': selectedDate,
                          });
                        },
                        child: const Text('Edit Jurnal', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String? count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              count ?? '0',
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentListSection(String title, List<Map<String, dynamic>> students, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                'Daftar Siswa $title:',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...students.map((student) {
            final ket = student['keterangan'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 20),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, color: Colors.white38, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: student['nama_siswa'] ?? '-',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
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
        ],
      ),
    );
  }
}
