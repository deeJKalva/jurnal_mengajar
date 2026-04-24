import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../color.dart';

class SiswaAttendanceHistoryScreen extends StatefulWidget {
  final int siswaId;
  final String status; // 'H', 'S', 'I', 'A'
  final String studentName;

  const SiswaAttendanceHistoryScreen({
    super.key,
    required this.siswaId,
    required this.status,
    required this.studentName,
  });

  @override
  State<SiswaAttendanceHistoryScreen> createState() => _SiswaAttendanceHistoryScreenState();
}

class _SiswaAttendanceHistoryScreenState extends State<SiswaAttendanceHistoryScreen> {
  final supabase = Supabase.instance.client;
  bool isLoading = true;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      setState(() => isLoading = true);
      
      // Fetch history with joins
      final response = await supabase
          .from('presensi_siswa')
          .select('''
            status,
            keterangan,
            jurnal:jurnal_harian!inner(
              tanggal,
              materi,
              jadwal:jadwal_mengajar!inner(
                guru:profiles(nama_lengkap),
                pelajaran:master_mata_pelajaran(nama_mata_pelajaran)
              )
            )
          ''')
          .eq('siswa_id', widget.siswaId)
          .eq('status', widget.status)
          .order('jurnal(tanggal)', ascending: false);

      history = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching attendance history: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _getStatusTitle() {
    switch (widget.status) {
      case 'H': return 'Hadir';
      case 'S': return 'Sakit';
      case 'I': return 'Izin';
      case 'A': return 'Alpha';
      default: return 'Presensi';
    }
  }

  Color _getStatusColor() {
    switch (widget.status) {
      case 'H': return Colors.green;
      case 'S': return Colors.blue;
      case 'I': return Colors.amber;
      case 'A': return Colors.red;
      default: return MainColor.thirdColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail ${_getStatusTitle()}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text(widget.studentName, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        backgroundColor: MainColor.secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : history.isEmpty
              ? _buildEmptyState()
              : _buildHistoryList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data ${_getStatusTitle()}',
            style: const TextStyle(color: Colors.white38, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];
        final jurnal = item['jurnal'];
        final dateStr = jurnal['tanggal'];
        final date = DateTime.parse(dateStr);
        final guruName = jurnal['jadwal']?['guru']?['nama_lengkap'] ?? '-';
        final mapel = jurnal['jadwal']?['pelajaran']?['nama_mata_pelajaran'] ?? '-';
        final ket = item['keterangan'] ?? (widget.status == 'I' ? '(Tidak ada keterangan)' : null);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _getStatusColor().withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _getStatusTitle(),
                      style: TextStyle(color: _getStatusColor(), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white10, height: 24),
              _buildDetailItem(Icons.book, 'Mata Pelajaran', mapel),
              const SizedBox(height: 12),
              _buildDetailItem(Icons.person, 'Guru Pengajar', guruName),
              if (ket != null) ...[
                const SizedBox(height: 12),
                _buildDetailItem(Icons.info_outline, 'Keterangan', ket, isLast: true),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: MainColor.thirdColor.withValues(alpha: 0.7)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
