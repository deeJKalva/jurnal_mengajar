import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../color.dart';
import '../controllers/siswa_controller.dart';
import 'siswa_form_screen.dart';
import 'siswa_attendance_history_screen.dart';

class SiswaDetailScreen extends StatelessWidget {
  final Map<String, dynamic> siswa;
  const SiswaDetailScreen({super.key, required this.siswa});

  @override
  Widget build(BuildContext context) {
    final SiswaController controller = Get.find<SiswaController>();
    final int siswaId = siswa['id'];

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Detail Siswa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          Obx(() {
            final currentSiswa = controller.allSiswa.firstWhere((s) => s['id'] == siswaId, orElse: () => siswa);
            return IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: () => Get.to(() => SiswaFormScreen(siswa: currentSiswa)),
            );
          }),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () => _showDeleteConfirmation(context, controller, siswaId),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        final currentSiswa = controller.allSiswa.firstWhere((s) => s['id'] == siswaId, orElse: () => siswa);
        final String status = currentSiswa['status'] ?? 'Baru';
        final String kelas = currentSiswa['master_kelas'] != null ? currentSiswa['master_kelas']['nama_kelas'] : 'Tanpa Kelas';
        
        final DateTime? tanggalMasuk = currentSiswa['tanggal_masuk'] != null
            ? DateTime.tryParse(currentSiswa['tanggal_masuk'])
            : null;
        final DateTime? tanggalKeluar = currentSiswa['tanggal_keluar'] != null
            ? DateTime.tryParse(currentSiswa['tanggal_keluar'])
            : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: _getStatusColor(status).withValues(alpha: 0.15),
                      child: Text(
                        currentSiswa['nama_siswa'].toString().substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          color: _getStatusColor(status),
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      currentSiswa['nama_siswa'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getStatusColor(status).withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Attendance Stats
              _buildSectionTitle('Rekap Presensi'),
              FutureBuilder<Map<String, int>>(
                future: _fetchAttendanceStats(siswaId),
                builder: (context, snapshot) {
                  final stats = snapshot.data ?? {'H': 0, 'S': 0, 'I': 0, 'A': 0};
                  return Row(
                    children: [
                      _buildAttendCard('Hadir', stats['H'] ?? 0, Colors.green, () => _toHistory(context, currentSiswa, 'H')),
                      _buildAttendCard('Sakit', stats['S'] ?? 0, Colors.blue, () => _toHistory(context, currentSiswa, 'S')),
                      _buildAttendCard('Izin', stats['I'] ?? 0, Colors.amber, () => _toHistory(context, currentSiswa, 'I')),
                      _buildAttendCard('Alfa', stats['A'] ?? 0, Colors.red, () => _toHistory(context, currentSiswa, 'A')),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Info Sections
              _buildSectionTitle('Informasi Akademik'),
              _buildInfoTile(Icons.numbers, 'NISN', currentSiswa['nisn']?.toString() ?? '-'),
              _buildInfoTile(Icons.class_, 'Kelas', kelas),

              const SizedBox(height: 24),
              _buildSectionTitle('Tanggal'),
              _buildInfoTile(
                Icons.login_rounded,
                'Tanggal Masuk',
                tanggalMasuk != null ? DateFormat('d MMMM yyyy', 'id_ID').format(tanggalMasuk) : '-',
              ),
              if (['Lulus', 'Pindah Keluar'].contains(status))
                _buildInfoTile(
                  Icons.logout_rounded,
                  'Tanggal Keluar / Lulus',
                  tanggalKeluar != null ? DateFormat('d MMMM yyyy', 'id_ID').format(tanggalKeluar) : '-',
                ),

              const SizedBox(height: 24),
              _buildSectionTitle('Kontak & Alamat'),
              _buildInfoTile(Icons.phone, 'Nomor HP', currentSiswa['nomor_hp'] ?? '-'),
              _buildInfoTile(Icons.location_on, 'Alamat', currentSiswa['alamat'] ?? '-'),

              const SizedBox(height: 24),
              _buildSectionTitle('Data Orang Tua'),
              _buildInfoTile(Icons.person, 'Nama Ibu', currentSiswa['nama_ibu'] ?? '-'),
              _buildInfoTile(Icons.contact_phone, 'Kontak Ibu', currentSiswa['kontak_ibu'] ?? '-'),
              const Divider(color: Colors.white10, height: 32),
              _buildInfoTile(Icons.person, 'Nama Ayah', currentSiswa['nama_ayah'] ?? '-'),
              _buildInfoTile(Icons.contact_phone, 'Kontak Ayah', currentSiswa['kontak_ayah'] ?? '-'),

              // Conditional section for Pindah Keluar
              if (status == 'Pindah Keluar') ...[
                const SizedBox(height: 24),
                _buildSectionTitle('Keterangan Kepindahan'),
                _buildInfoTile(
                  Icons.info_outline_rounded,
                  'Alasan / Keterangan Pindah Keluar',
                  currentSiswa['alasan_pindah'] ?? '-',
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAttendCard(String label, int count, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 8, bottom: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  void _toHistory(BuildContext context, Map<String, dynamic> currentSiswa, String statusCode) {
    Get.to(() => SiswaAttendanceHistoryScreen(
      siswaId: currentSiswa['id'],
      status: statusCode,
      studentName: currentSiswa['nama_siswa'],
    ));
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(color: MainColor.thirdColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Baru': return Colors.green;
      case 'Aktif': return Colors.green; // Backward compat
      case 'Lulus': return MainColor.thirdColor;
      case 'Pindah Keluar': return Colors.orange;
      case 'Pindah Masuk': return Colors.purpleAccent;
      default: return Colors.grey;
    }
  }

  Future<Map<String, int>> _fetchAttendanceStats(int siswaId) async {
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('presensi_siswa')
          .select('status')
          .eq('siswa_id', siswaId);

      int H = 0, S = 0, I = 0, A = 0;
      for (var p in response) {
        final s = p['status'].toString().toUpperCase();
        if (s == 'HADIR' || s == 'H') {
          H++;
        } else if (s == 'SAKIT' || s == 'S') {
          S++;
        } else if (s == 'IZIN' || s == 'I') {
          I++;
        } else if (s == 'ALPHA' || s == 'A' || s == 'ALFA') {
          A++;
        }
      }
      return {'H': H, 'S': S, 'I': I, 'A': A};
    } catch (e) {
      return {'H': 0, 'S': 0, 'I': 0, 'A': 0};
    }
  }

  void _showDeleteConfirmation(BuildContext context, SiswaController controller, int id) {
    Get.dialog(
      AlertDialog(
        backgroundColor: MainColor.secondaryColor,
        title: const Text('Hapus Siswa', style: TextStyle(color: Colors.white)),
        content: const Text('Apakah Anda yakin ingin menghapus data siswa ini? Tindakan ini tidak dapat dibatalkan.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Get.back();
              controller.deleteSiswa(id);
              Get.back();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
