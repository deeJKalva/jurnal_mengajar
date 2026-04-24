import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color.dart';
import '../controllers/kelas_controller.dart';

class KelasFormScreen extends StatefulWidget {
  final Map<String, dynamic>? kelas;
  const KelasFormScreen({super.key, this.kelas});

  @override
  State<KelasFormScreen> createState() => _KelasFormScreenState();
}

class _KelasFormScreenState extends State<KelasFormScreen> {
  final KelasController controller = Get.find<KelasController>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jumlahSiswaController = TextEditingController();
  int? _selectedPeriodeId;

  @override
  void initState() {
    super.initState();
    if (widget.kelas != null) {
      _namaController.text = widget.kelas!['nama_kelas'] ?? '';
      _jumlahSiswaController.text = widget.kelas!['jumlah_siswa']?.toString() ?? '0';
      _selectedPeriodeId = widget.kelas!['periode_id'];
    } else if (controller.periods.isNotEmpty) {
      // Find the active period to set as default if possible
      final activePeriod = controller.periods.firstWhere(
        (p) => p['is_active'] == true,
        orElse: () => controller.periods.first,
      );
      _selectedPeriodeId = activePeriod['id'];
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jumlahSiswaController.dispose();
    super.dispose();
  }

  void _save() {
    final nama = _namaController.text.trim();
    final jumlahSiswaStr = _jumlahSiswaController.text.trim();

    if (nama.isEmpty || _selectedPeriodeId == null || jumlahSiswaStr.isEmpty) {
      Get.snackbar('Input Kosong', 'Semua field harus diisi',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final jumlahSiswa = int.tryParse(jumlahSiswaStr) ?? 0;

    if (widget.kelas == null) {
      controller.createKelas(nama, _selectedPeriodeId!, jumlahSiswa);
    } else {
      controller.updateKelas(widget.kelas!['id'], nama, _selectedPeriodeId!, jumlahSiswa);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.kelas != null;

    return Scaffold(
      backgroundColor: MainColor.primaryColor,
      appBar: AppBar(
        backgroundColor: MainColor.thirdColor,
        elevation: 0,
        title: const Text('Kelas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () {
                Get.defaultDialog(
                  title: 'Hapus Kelas',
                  middleText: 'Apakah Anda yakin ingin menghapus kelas ini?',
                  textConfirm: 'Ya',
                  textCancel: 'Tidak',
                  confirmTextColor: Colors.white,
                  onConfirm: () => controller.deleteKelas(widget.kelas!['id']),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Periode',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedPeriodeId,
                      dropdownColor: MainColor.secondaryColor,
                      style: const TextStyle(color: Colors.white),
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                      isExpanded: true,
                      items: controller.periods.map((p) {
                        return DropdownMenuItem<int>(
                          value: p['id'],
                          child: Text(p['nama_periode'] ?? '-'),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedPeriodeId = val),
                    ),
                  ),
                )),
            const SizedBox(height: 24),
            
            const Text(
              'Nama',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _namaController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                fillColor: Colors.white.withValues(alpha: 0.1),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                hintText: 'Contoh: X RPL 1',
                hintStyle: const TextStyle(color: Colors.white24),
              ),
            ),
            const SizedBox(height: 24),
            
            const Text(
              'Jumlah Siswa',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _jumlahSiswaController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                fillColor: Colors.white.withValues(alpha: 0.1),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainColor.thirdColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _save,
                child: const Text(
                  'Simpan',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
